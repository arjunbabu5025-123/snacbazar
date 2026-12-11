import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

typedef GeoPermissionChecker = Future<LocationPermission> Function();
typedef PermissionStatusChecker = Future<PermissionStatus> Function(
  Permission permission,
);
typedef PermissionRequester = Future<PermissionStatus> Function(
  Permission permission,
);
typedef AndroidSdkProvider = Future<int> Function();

/// Centralized, serialized runtime permission coordinator.
///
/// Android's `Activity.requestPermissions` only allows one active permission
/// request at a time. Calling `geolocator` and `permission_handler`
/// simultaneously drops results (`grantResults` empty) and can leave Dart
/// `Future`s hanging forever. All startup and location permission requests must
/// go through this service so they execute strictly one-by-one with timeouts
/// and never overlap at the native layer even after a Dart-side timeout.
class AppPermissionService {
  AppPermissionService._();

  static final AppPermissionService instance = AppPermissionService._();

  static const Duration _defaultTimeout = Duration(seconds: 12);

  Future<void> _queue = Future<void>.value();
  Future<PermissionStatus>? _inFlightNativeRequest;
  int? _cachedAndroidSdkInt;

  GeoPermissionChecker _geoCheckPermission = Geolocator.checkPermission;
  PermissionStatusChecker _checkStatus = (p) => p.status;
  PermissionRequester _requestPermission = (p) => p.request();
  AndroidSdkProvider? _androidSdkOverride;

  /// Whether a native OS permission request Future is still unresolved.
  bool get hasInFlightNativeRequest => _inFlightNativeRequest != null;

  @visibleForTesting
  void configureForTesting({
    GeoPermissionChecker? geoCheckPermission,
    PermissionStatusChecker? checkStatus,
    PermissionRequester? requestPermission,
    AndroidSdkProvider? androidSdkProvider,
  }) {
    _geoCheckPermission = geoCheckPermission ?? Geolocator.checkPermission;
    _checkStatus = checkStatus ?? ((p) => p.status);
    _requestPermission = requestPermission ?? ((p) => p.request());
    _androidSdkOverride = androidSdkProvider;
    _cachedAndroidSdkInt = null;
  }

  @visibleForTesting
  void resetForTesting() {
    _queue = Future<void>.value();
    _inFlightNativeRequest = null;
    _cachedAndroidSdkInt = null;
    _geoCheckPermission = Geolocator.checkPermission;
    _checkStatus = (p) => p.status;
    _requestPermission = (p) => p.request();
    _androidSdkOverride = null;
  }

  /// Serializes permission operations so queued tasks run strictly sequentially
  /// and the lock always advances on success, failure, timeout, or exception.
  Future<T> _enqueue<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.catchError((_) {}).then((_) async {
      try {
        final result = await action();
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e, st) {
        if (!completer.isCompleted) {
          completer.completeError(e, st);
        }
      }
    });
    return completer.future;
  }

  Future<int> _getAndroidSdkInt() async {
    if (_androidSdkOverride != null) {
      return await _androidSdkOverride!();
    }
    if (!Platform.isAndroid) return 0;
    if (_cachedAndroidSdkInt != null) return _cachedAndroidSdkInt!;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      _cachedAndroidSdkInt = info.version.sdkInt;
      return _cachedAndroidSdkInt!;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppPermissionService: failed to read Android SDK int: $e');
      }
      return 33;
    }
  }

  /// Executes a single native `.request()` call with timeout protection while
  /// preventing a second native `ActivityCompat.requestPermissions` dialog from
  /// launching if a timed-out native Future is still unresolved.
  Future<PermissionStatus> _runNativeRequest(
    Permission permission,
    Duration timeout,
  ) async {
    if (_inFlightNativeRequest != null) {
      // Give an immediately settling future a tiny window to clear, otherwise
      // skip launching an overlapping native dialog.
      await _inFlightNativeRequest!.timeout(
        const Duration(milliseconds: 20),
        onTimeout: () => PermissionStatus.denied,
      );
      if (_inFlightNativeRequest != null) {
        if (kDebugMode) {
          debugPrint(
            'AppPermissionService: skipping ${permission.toString()} while prior native dialog is still active',
          );
        }
        return await _checkStatus(permission);
      }
    }

    final nativeFuture = _requestPermission(permission);
    _inFlightNativeRequest = nativeFuture;
    unawaited(
      nativeFuture.then(
        (_) {
          if (identical(_inFlightNativeRequest, nativeFuture)) {
            _inFlightNativeRequest = null;
          }
        },
        onError: (Object error) {
          if (identical(_inFlightNativeRequest, nativeFuture)) {
            _inFlightNativeRequest = null;
          }
          if (kDebugMode) {
            debugPrint(
              'AppPermissionService: native request error for $permission: $error',
            );
          }
        },
      ),
    );

    return await nativeFuture.timeout(
      timeout,
      onTimeout: () {
        if (kDebugMode) {
          debugPrint(
            'AppPermissionService: ${permission.toString()} request timed out',
          );
        }
        return PermissionStatus.denied;
      },
    );
  }

  /// Checks whether location access (coarse or fine) is already granted.
  Future<bool> isLocationGranted() async {
    try {
      final geoPermission = await _geoCheckPermission();
      if (geoPermission == LocationPermission.whileInUse ||
          geoPermission == LocationPermission.always) {
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppPermissionService: Geolocator.checkPermission error: $e');
      }
    }

    try {
      final status = await _checkStatus(Permission.locationWhenInUse);
      return status.isGranted || status.isLimited;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppPermissionService: locationWhenInUse status error: $e');
      }
      return false;
    }
  }

  /// Checks and (optionally) requests foreground location permission.
  ///
  /// Never requests background location at startup and never pops a dialog
  /// when coarse/fine location is already granted or permanently denied.
  Future<PermissionStatus> ensureLocationPermission({
    bool requestIfDenied = true,
    Duration timeout = _defaultTimeout,
  }) {
    return _enqueue<PermissionStatus>(() async {
      try {
        // Respect existing coarse or fine grant reported by Geolocator so
        // Android 12+ "Approximate" grants don't trigger duplicate prompts.
        final geoPermission = await _geoCheckPermission();
        if (geoPermission == LocationPermission.whileInUse ||
            geoPermission == LocationPermission.always) {
          return PermissionStatus.granted;
        }
        if (geoPermission == LocationPermission.deniedForever) {
          return PermissionStatus.permanentlyDenied;
        }

        final currentStatus = await _checkStatus(Permission.locationWhenInUse);
        if (currentStatus.isGranted ||
            currentStatus.isLimited ||
            currentStatus.isPermanentlyDenied ||
            currentStatus.isRestricted) {
          return currentStatus;
        }

        if (!requestIfDenied) {
          return currentStatus;
        }

        return await _runNativeRequest(Permission.locationWhenInUse, timeout);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AppPermissionService: location permission error: $e');
        }
        return PermissionStatus.denied;
      }
    });
  }

  /// Checks and (optionally) requests notification permission.
  ///
  /// On Android < 13 (API < 33), `POST_NOTIFICATIONS` is not a runtime dialog,
  /// so this returns the current status without prompting.
  Future<PermissionStatus> ensureNotificationPermission({
    bool requestIfDenied = true,
    Duration timeout = _defaultTimeout,
  }) {
    return _enqueue<PermissionStatus>(() async {
      try {
        if (_androidSdkOverride != null || Platform.isAndroid) {
          final sdkInt = await _getAndroidSdkInt();
          if (sdkInt < 33) {
            return await _checkStatus(Permission.notification);
          }
        }

        final currentStatus = await _checkStatus(Permission.notification);
        if (currentStatus.isGranted ||
            currentStatus.isLimited ||
            currentStatus.isPermanentlyDenied ||
            currentStatus.isRestricted) {
          return currentStatus;
        }

        if (!requestIfDenied) {
          return currentStatus;
        }

        return await _runNativeRequest(Permission.notification, timeout);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AppPermissionService: notification permission error: $e');
        }
        return PermissionStatus.denied;
      }
    });
  }

  /// Requests startup permissions strictly sequentially with per-step timeouts.
  Future<Map<String, PermissionStatus>> requestStartupPermissions({
    Duration perPermissionTimeout = const Duration(seconds: 10),
  }) async {
    final locationStatus = await ensureLocationPermission(
      requestIfDenied: true,
      timeout: perPermissionTimeout,
    );

    // If the location OS dialog timed out and is still active, avoid starting
    // another prompt or waiting a second full timeout on Splash.
    final notificationStatus = hasInFlightNativeRequest
        ? await _enqueue<PermissionStatus>(
            () => _checkStatus(Permission.notification),
          )
        : await ensureNotificationPermission(
            requestIfDenied: true,
            timeout: perPermissionTimeout,
          );

    return <String, PermissionStatus>{
      'location': locationStatus,
      'notification': notificationStatus,
    };
  }
}
