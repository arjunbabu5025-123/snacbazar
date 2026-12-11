import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';

import '../Model/Dynamic/BusinessProfile.dart';
import '../Model/Dynamic/LikeResponse.dart';
import '../SrankBazaar.dart';

class FilterProvider with ChangeNotifier {
  // ----------------- Short By -----------------
  String _shortBy = "name";
  String get shortBy => _shortBy;

  void shortByFun(String newValue) {
    _shortBy = newValue;
    notifyListeners();
  }

  List<Map<String, String>> get shortByList => [
        {"title": "sort_a_to_z", "value": "name"},
        {"title": "distance", "value": "distance"},
        {"title": "relevance", "value": "relevance"},
      ];

  // ----------------- Business Type -----------------
  String _businessType = "All";
  String get businessType => _businessType;

  void businessTypeFun(String newValue) {
    _businessType = newValue;
    notifyListeners();
  }

  List<Map<String, String>> get businessTypeList => [
        {"title": "all", "value": "All"},
        {"title": "seller", "value": "Seller"},
        {"title": "trader", "value": "Trader"},
        {"title": "manufacturer", "value": "Manufacturer"},
        {"title": "manufacturer_trader", "value": "Manufacturer/Trader"},
        {"title": "trader_seller", "value": "Trader/Seller"},
        {"title": "serviceProvider", "value": "Service Provider"},
      ];

  // ----------------- Rating -----------------
  String _rating = "All";
  String get rating => _rating;

  void ratingFun(String newValue) {
    _rating = newValue;
    notifyListeners();
  }

  List<Map<String, String>> get ratingList => [
        {"title": "all", "value": "All"},
        {"title": "4.0+", "value": "4"},
        {"title": "3.0+", "value": "3"},
        {"title": "2.0+", "value": "2"},
        {"title": "1.0+", "value": "1"},
      ];
}

class FilteredBusinessProvider with ChangeNotifier {
  // -----------------Like Api Provider
  LikeResponse? _likeResponse;
  LikeResponse? get likeResponse => _likeResponse;

  Future<LikeResponse?> setLikeResponse(String businessId) async {
    try {
      final response = await SrankBazaar.likeFetchBusiness(businessId);
      print(response!.body);
      // ignore: unnecessary_null_comparison
      if (response != null && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        _likeResponse = LikeResponse.fromJson(decoded);
        notifyListeners(); // update UI if using Provider
        return _likeResponse; // return the object
      }
    } catch (e) {
      debugPrint("Error fetching like response: $e");
    }
    return null; // fallback
  }

  List<BusinessProfile> _allItems = [];
  List<BusinessProfile> _filteredItems = [];

  List<BusinessProfile> get filteredItems => _filteredItems;

  void setAllItems(List<BusinessProfile> items, BuildContext context) {
    _allItems = items;
    applyFilters(filter: Provider.of<FilterProvider>(context, listen: false));
  }

  void applyFilters({required FilterProvider filter}) {
    List<BusinessProfile> tempList = [..._allItems];

    // Filter by Business Type
    if (filter.businessType != 'All') {
      tempList = tempList
          .where((item) =>
              (item.businessType ?? '').toLowerCase() ==
              filter.businessType.toLowerCase())
          .toList();
    }

    // Filter by Rating
    if (filter.rating != 'All') {
      double selectedRating = double.tryParse(filter.rating) ?? 0.0;
      tempList = tempList
          .where((item) =>
              double.tryParse(item.rating ?? '0.0') != null &&
              double.parse(item.rating ?? '0.0') >= selectedRating)
          .toList();
    }

    // Sort by
    if (filter.shortBy == 'name') {
      tempList.sort(
          (a, b) => (a.businessName ?? '').compareTo(b.businessName ?? ''));
    } else if (filter.shortBy == 'rating') {
      tempList.sort((b, a) => (double.tryParse(a.rating ?? '0.0') ?? 0.0)
          .compareTo(double.tryParse(b.rating ?? '0.0') ?? 0.0));
    } else if (filter.shortBy == 'distance') {
      tempList.sort((a, b) => (double.tryParse(a.distance ?? '0.0') ?? 0.0)
          .compareTo(double.tryParse(b.distance ?? '0.0') ?? 0.0));
    }

    _filteredItems = tempList;
    notifyListeners();
  }
}

class AddBusinessCategory with ChangeNotifier {
  // Selected business type
  String _businessType = "Select Business Type";
  String get businessType => _businessType;

  // Error text for validation
  String? _errorText;
  String? get errorText => _errorText;

  // Lock state to prevent dropdown change
  bool _isLockedToServiceProvider = false;
  bool get isLockedToServiceProvider => _isLockedToServiceProvider;

  /// Set selected business type (only if not locked)
  void setBusinessType(String newValue) {
    if (_isLockedToServiceProvider && newValue != "Service Provider") {
      return; // Don't allow change if locked
    }
    _businessType = newValue;
    _errorText = null; // Clear error on change
    notifyListeners();
  }

  /// Validate selected business type
  bool validateBusinessType() {
    if (_businessType == "Select Business Type") {
      _errorText = "select_valid_business_type".tr;
      notifyListeners();
      return false;
    }
    _errorText = null;
    notifyListeners();
    return true;
  }

  /// Lock selection to "Service Provider"
  void lockToServiceProvider() {
    _businessType = "Service Provider";
    _isLockedToServiceProvider = true;
    _errorText = null;
    notifyListeners();
  }

  /// Unlock business type selection
  void unlockBusinessType() {
    _isLockedToServiceProvider = false;
    notifyListeners();
  }

  /// Business type dropdown list
  List<Map<String, String>> get businessTypeList => [
        {"title": "select_business".tr, "value": "Select Business Type"},
        {"title": "seller".tr, "value": "Seller"},
        {"title": "trader".tr, "value": "Trader"},
        {"title": "manufacturer".tr, "value": "Manufacturer"},
        {"title": "manufacturer_trader".tr, "value": "Manufacturer/Trader"},
        {"title": "trader_seller".tr, "value": "Trader/Seller"},
        {"title": "service_provider".tr, "value": "Service Provider"},
      ];
}
