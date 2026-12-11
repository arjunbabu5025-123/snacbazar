import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:srankbazaar/UserRepository.dart';
import 'package:srankbazaar/service/app_permission_service.dart';

class SplashScreenState with ChangeNotifier {
  PermissionStatus _locationStatus = PermissionStatus.denied;
  PermissionStatus _notificationStatus = PermissionStatus.denied;

  PermissionStatus get locationStatus => _locationStatus;
  PermissionStatus get notificationStatus => _notificationStatus;

  /// Pure session validation — never blocks on OS permission dialogs.
  bool checkLoginStatus() {
    final suid = UserRepository.getSUID();
    return suid != null && suid.isNotEmpty;
  }

  /// Requests startup permissions sequentially with timeout & error safety.
  /// Any error, cancellation, or timeout resolves cleanly so Splash never hangs.
  Future<void> requestPermissionsSafely({
    Duration overallTimeout = const Duration(seconds: 22),
  }) async {
    try {
      final results = await AppPermissionService.instance
          .requestStartupPermissions(
            perPermissionTimeout: const Duration(seconds: 10),
          )
          .timeout(
            overallTimeout,
            onTimeout: () => <String, PermissionStatus>{},
          );

      _locationStatus = results['location'] ?? PermissionStatus.denied;
      _notificationStatus = results['notification'] ?? PermissionStatus.denied;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SplashScreenState: permission flow failed safely: $e');
      }
    }
  }
}
