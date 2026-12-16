import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';

import '../Model/Dynamic/BusinessProfile.dart';
import '../SrankBazaar.dart';
import '../utils/json_parsers.dart';

class BusinessProfileProvider extends ChangeNotifier {
  Future<List<BusinessProfile>> fetchCategory(
      String id, Position? position) async {
    try {
      final response = await SrankBazaar.categorywisebusinesslist(id, position);

      if (response != null && response.statusCode == 200) {
        return await parseJsonPayload(response.body, parseBusinessProfileList);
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
