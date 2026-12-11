import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../../../Model/Dynamic/RedeemHistoryResponse.dart';

class RewardsProvider with ChangeNotifier {
  int selectedTab = 0; // 0 = redemption, 1 = additionalOptions

  void setTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  List<RedeemHistory> _redeemHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RedeemHistory> get redeemHistory => _redeemHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRedeemHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await SrankBazaar.redeemRecord();

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true && data["data"] != null) {
          _redeemHistory = (data["data"] as List)
              .map((e) => RedeemHistory.fromJson(e))
              .toList();
        } else {
          _redeemHistory = [];
          _errorMessage = "No history found.";
        }
      } else {
        _errorMessage =
            "Failed: ${response?.statusCode ?? 'No response from server'}";
      }
    } catch (e) {
      _errorMessage = "Error: $e";
    }

    _isLoading = false;
    notifyListeners();
  }
}
