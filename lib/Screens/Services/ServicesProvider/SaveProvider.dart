import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../Comptech.dart';

class SaveProvider with ChangeNotifier {


  final Map<String, bool> _saved = {}; // businessId → saved status

  bool isSaved(String businessId) => _saved[businessId] ?? false;

  Future<void> fetchSave(String businessId) async {
    try {
      final response = await SrankBazaar.saveFetchBusiness(businessId);

      if (response != null && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        final savedByMe = decoded['saved_by_me'] ?? false;
        _saved[businessId] = savedByMe;
        notifyListeners(); // update UI
      }
    } catch (e) {
      debugPrint("Error fetching save for $businessId: $e");
    }
  }

  Future<void> toggleSave(String businessId) async {
    try {
      final response = await SrankBazaar.saveFetchBusiness(businessId);

      if (response != null && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        final savedByMe = decoded['saved_by_me'] ?? false;
        _saved[businessId] = savedByMe;
        notifyListeners(); // update UI
      }
    } catch (e) {
      debugPrint("Error toggling save for $businessId: $e");
    }
  }
}
