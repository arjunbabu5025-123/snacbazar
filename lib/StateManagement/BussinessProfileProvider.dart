import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';

import '../Model/Dynamic/BusinessProfile.dart';
import '../SrankBazaar.dart';

class BusinessProfileProvider extends ChangeNotifier {
  Future<List<BusinessProfile>> fetchCategory(
      String id, Position? position) async {
    try {
      final response = await SrankBazaar.categorywisebusinesslist(id, position);

      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryList = jsonDecode(response.body);
        return categoryList
            .map((json) => BusinessProfile.fromJson(json))
            .toList();
      } else {
        print("Failed to load categories: ${response?.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error making the request: $e");
      return [];
    }
  }
}
