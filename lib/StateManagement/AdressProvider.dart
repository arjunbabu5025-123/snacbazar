import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';

import '../Model/Dynamic/Weather.dart';
import '../UserRepository.dart';
import '../SrankBazaar.dart';
import '../service/app_permission_service.dart';

class AddressProvider with ChangeNotifier {
  /// ===============================
  /// DEFAULT FALLBACK LOCATION
  /// ===============================
  static const double defaultLat = 28.6139; // Delhi
  static const double defaultLng = 77.2090;

  WeatherModel? _weather;
  Placemark? _placemark;
  Position? _position;

  bool _isLoading = false;
  String? _error;
  Future<void>? _inFlightUpdate;
  String? _lastResolvedPin;

  WeatherModel? get weather => _weather;
  Placemark? get placemark => _placemark;
  Position? get position => _position;
  double get latitude => _position?.latitude ?? defaultLat;
  double get longitude => _position?.longitude ?? defaultLng;
  bool get isLoading => _isLoading;
  String? get hasError => _error;

  /// ===============================
  /// WEATHER FETCH
  /// ===============================
  Future<void> fetchWeather(double lat, double lng) async {
    try {
      final res = await SrankBazaar.weather(
        lat: lat.toString(),
        lon: lng.toString(),
      );

      if (res == null || res.statusCode != 200) return;

      final data = json.decode(res.body);
      if (data is Map<String, dynamic> && data.containsKey('current_weather')) {
        _weather = WeatherModel.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) print('Weather error: $e');
    }
  }

  /// ===============================
  /// MAIN LOCATION METHOD
  /// ===============================
  Future<void> updateLocationData(
    BuildContext context, {
    bool requestPermissionIfDenied = false,
    bool forceRefresh = false,
  }) {
    if (_inFlightUpdate != null && !forceRefresh) {
      return _inFlightUpdate!;
    }

    final future = _performLocationUpdate(
      requestPermissionIfDenied: requestPermissionIfDenied,
    );
    _inFlightUpdate = future;
    future.whenComplete(() {
      if (identical(_inFlightUpdate, future)) {
        _inFlightUpdate = null;
      }
    });
    return future;
  }

  Future<void> _performLocationUpdate({
    required bool requestPermissionIfDenied,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      /// 1️⃣ Location service check
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _useDefaultLocation();
        return;
      }

      /// 2️⃣ Check existing permission first (never trigger concurrent dialogs at startup)
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied &&
          requestPermissionIfDenied) {
        await AppPermissionService.instance.ensureLocationPermission(
          requestIfDenied: true,
        );
        permission = await Geolocator.checkPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        _useDefaultLocation();
        return;
      }

      /// 3️⃣ Try to get user's live GPS position, falling back to last known position
      Position? resolvedPosition;
      try {
        resolvedPosition = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (e) {
        if (kDebugMode) {
          print("getCurrentPosition failed, trying last known position: $e");
        }
        resolvedPosition = await Geolocator.getLastKnownPosition();
      }

      if (resolvedPosition == null) {
        _useDefaultLocation();
        return;
      }

      _position = resolvedPosition;

      await _processLocation(
        lat: resolvedPosition.latitude,
        lng: resolvedPosition.longitude,
      );
    } catch (e) {
      if (kDebugMode) print("Location error: $e");
      _useDefaultLocation();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ===============================
  /// PROCESS LOCATION (CORE LOGIC)
  /// ===============================
  Future<void> _processLocation({
    required double lat,
    required double lng,
  }) async {
    final weatherFuture = fetchWeather(lat, lng);

    try {
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        _placemark = placemarks.first;

        final String? pin = _placemark?.postalCode;
        final String city = _placemark?.locality ??
            _placemark?.subAdministrativeArea ??
            '';

        /// Skip redundant pincode network lookup if the same pincode was already resolved cleanly
        final savedDistrict = UserRepository.getDistrict();
        if (pin != null &&
            pin.isNotEmpty &&
            pin == _lastResolvedPin &&
            savedDistrict != null &&
            savedDistrict.isNotEmpty) {
          await weatherFuture;
          return;
        }

        /// 3️⃣ Try PIN → District API without letting a lookup failure reset live placemark
        if (pin != null && pin.isNotEmpty) {
          try {
            final res = await SrankBazaar.getDistrict(pinCode: pin);
            if (res != null && res.statusCode == 200) {
              final decoded = jsonDecode(res.body);
              final Map<String, dynamic>? root =
                  decoded is List && decoded.isNotEmpty
                      ? (decoded.first is Map<String, dynamic>
                          ? decoded.first as Map<String, dynamic>
                          : null)
                      : (decoded is Map<String, dynamic> ? decoded : null);

              final postOffices = root?['PostOffice'];
              if (postOffices is List && postOffices.isNotEmpty) {
                final firstOffice = postOffices.first;
                if (firstOffice is Map) {
                  final district = firstOffice['District']?.toString() ?? '';
                  final state = firstOffice['State']?.toString() ?? '';
                  if (district.isNotEmpty) {
                    _lastResolvedPin = pin;
                    UserRepository.setDistrict(district);
                    UserRepository.setState(state);
                    await weatherFuture;
                    return;
                  }
                }
              }
            }
          } catch (e) {
            if (kDebugMode) print("District lookup error: $e");
          }
        }

        /// 4️⃣ Fallback to placemark city/state
        if (city.isNotEmpty) {
          UserRepository.setDistrict(city);
          UserRepository.setState(_placemark?.administrativeArea ?? '');
          await weatherFuture;
          return;
        }
        await weatherFuture;
        return;
      }
    } catch (e) {
      if (kDebugMode) print("Placemark error: $e");
    }

    await weatherFuture;

    /// 5️⃣ FINAL FALLBACK (only if reverse geocoding failed completely)
    if (_placemark == null) {
      _useDefaultLocation();
    }
  }

  /// ===============================
  /// DEFAULT LOCATION HANDLER
  /// ===============================
  void _useDefaultLocation() {
    if (kDebugMode) {
      print("⚠️ Using default location");
    }

    fetchWeather(defaultLat, defaultLng);

    UserRepository.setDistrict("New Delhi");
    UserRepository.setState("Delhi");
  }

  /// ===============================
  /// DATE
  /// ===============================
  DateTime _currentDate = DateTime.now();

  String get formattedDate =>
      DateFormat('E').format(_currentDate);

  void refreshDate() {
    _currentDate = DateTime.now();
    notifyListeners();
  }
}
