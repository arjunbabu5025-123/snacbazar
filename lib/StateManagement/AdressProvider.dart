import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import '../Comptech.dart';
import '../Model/Dynamic/Weather.dart';
import '../UserRepository.dart';

class AddressProvider with ChangeNotifier {
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get hasError => _error;

  Future<void> fetchWeather(double lat, double lon) async {
    _isLoading = true;
    _error = null;

    try {
      final res = await SrankBazaar.weather(
        lat: lat.toString(),
        lon: lon.toString(),
      );

      if (res == null) {
        _error = 'No response from server';
        return;
      }

      if (res.statusCode != 200) {
        _error = 'Server error: ${res.statusCode}';
        return;
      }

      final Map<String, dynamic> jsonData = json.decode(res.body);
      if (!jsonData.containsKey('current_weather')) {
        _error = 'Missing "current_weather" in response';
        return;
      }

      _weather = WeatherModel.fromJson(jsonData);

    } catch (e, stackTrace) {
      _error = 'Failed to fetch weather: $e';
      if (kDebugMode) {
        print('❌ Error fetching weather: $e');
        print(stackTrace);
      }
    } finally {
      _isLoading = false;
    }
  }



  Placemark? _placemark;
  Position? _position;

  Placemark? get placemark => _placemark;
  Position? get position => _position;

  Future<void> updateLocationData(BuildContext context) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await Geolocator.openAppSettings();
          return;
        }
      }

      // Get current position
      _position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      // fetchWeather(_position!.latitude, _position!.longitude);
      fetchWeather(  _position!.latitude,
          _position!.longitude);
      // Fetch address from coordinates (if needed)
      //
      // List<Placemark> placemarks = await placemarkFromCoordinates(
      //   _position!.latitude,
      //   _position!.longitude,
      // );
        List<Placemark> placemarks = await placemarkFromCoordinates(
      28.58439,
      77.3187265,
        );
      //   List<Placemark> placemarks = await placemarkFromCoordinates(
      //     25.6080144,85.0606412
      //   );
      if (placemarks.isNotEmpty) {
        _placemark = placemarks.first;
        SrankBazaar.getDistrict(pinCode: placemarks.first.postalCode!)
            .then((response) {
          var jsonResponse = jsonDecode(response!.body);
          if (jsonResponse['PostOffice'] != null) {
            var postOffices = jsonResponse['PostOffice'];
            UserRepository.setDistrict(postOffices[0]['District']);
            UserRepository.setState(postOffices[0]['State']);
          } else {
            UserRepository.setDistrict('');
            UserRepository.setState('');
          }
        });
      }
      notifyListeners();
    } catch (e) {
      print("Error fetching location: $e");
    }
  }

  DateTime _currentDate = DateTime.now();

  DateTime get currentDate => _currentDate;

  String get formattedDate {
    return DateFormat('E').format(_currentDate);
  }

  void refreshDate() {
    _currentDate = DateTime.now();
    notifyListeners();
  }
}

// class HomeManagement extends ChangeNotifier {
//   Placemark? _placemark;
//
//   Placemark? get placemark => _placemark;
//
//   Future<void >  addressLocation(BuildContext context)async {
//     getCurrentAddress(context).then((placemark)  {
//       _placemark=placemark;
//       SrankBazaar.getDistrict(pinCode: _placemark!.postalCode.toString());
//       notifyListeners();
//     });
//
//   }
// }
