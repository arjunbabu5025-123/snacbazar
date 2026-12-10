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

  WeatherModel? get weather => _weather;
  Placemark? get placemark => _placemark;
  Position? get position => _position;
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
      if (data.containsKey('current_weather')) {
        _weather = WeatherModel.fromJson(data);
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

      /// 3️⃣ Try to get user position with bounded timeout
      _position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      double lat;
      double lng;

      if (kDebugMode) {
        lat = 28.5222018;
        lng = 77.4004522;
      } else {
        // Release mode me actual GPS coordinates
        lat = _position!.latitude;
        lng = _position!.longitude;
      }

      await _processLocation(lat: lat, lng: lng);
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
    await fetchWeather(lat, lng);

    try {
      List<Placemark> placemarks =
      await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        _placemark = placemarks.first;

        String? pin = _placemark?.postalCode;
        String city =
            _placemark?.locality ??
                _placemark?.subAdministrativeArea ??
                '';

        /// 3️⃣ Try PIN → District API
        if (pin != null && pin.isNotEmpty) {
          final res = await SrankBazaar.getDistrict(pinCode: pin);
          if (res != null && res.statusCode == 200) {
            final jsonRes = jsonDecode(res.body);

            if (jsonRes['PostOffice'] != null) {
              UserRepository.setDistrict(
                  jsonRes['PostOffice'][0]['District']);
              UserRepository.setState(
                  jsonRes['PostOffice'][0]['State']);
              return;
            }
          }
        }

        /// 4️⃣ Fallback to placemark city
        if (city.isNotEmpty) {
          UserRepository.setDistrict(city);
          UserRepository.setState(
              _placemark?.administrativeArea ?? '');
          return;
        }
      }
    } catch (e) {
      if (kDebugMode) print("Placemark error: $e");
    }

    /// 5️⃣ FINAL FALLBACK
    _useDefaultLocation();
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
