import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../SrankBazaar.dart';
import '../Model/AdSetModelPrice.dart';
import '../Model/AdsetUploadResponseModel.dart';

class Adsetproviderhome extends ChangeNotifier {
  bool _data = false;

  bool get data => _data;

  void changer() {
    _data = !_data;
    notifyListeners();
  }

  bool _dataPac = false;

  bool get dataPac => _dataPac;

  void changerPac() {
    _dataPac = !_dataPac;
    notifyListeners();
  }

  List<AdSetModelPrice> _adSetModelPrice = [];
  List<AdSetModelPrice> get adSetModelPrice => _adSetModelPrice;

  Future<void> fetchAdsetPrice() async {
    try {
      final response =
          await SrankBazaar.adSetPrice(); // Fetch the JSON response

      if (response != null && response.statusCode == 200) {
        final List<dynamic> adSetModelList = jsonDecode(response.body);
        _adSetModelPrice = adSetModelList
            .map((json) => AdSetModelPrice.fromJson(json))
            .toList();
        notifyListeners();
      } else {
        ("failed_load_categories: ${response!.statusCode}".tr);
      }
    } catch (e) {
      ("error_making_request: $e".tr);
    }
  }

  String? getPrice(String months, String adsetType, String bannerPlace) {
    try {
      final matched = _adSetModelPrice.firstWhere(
        (element) =>
            element.months == months &&
            element.adsettype == adsetType &&
            element.bannerPlace == bannerPlace,
      );
      return matched.price;
    } catch (e) {
      return null; // if not found
    }
  }

  List<AdsetUploadResponseModel> _adsetHistoryPage = [];
  List<AdsetUploadResponseModel> get adsetHistoryPage => _adsetHistoryPage;

  bool _adsetHistoryProgress = true;
  bool get adsetHistoryProgress => _adsetHistoryProgress;

  Future<void> adsetHistory() async {
    _adsetHistoryProgress = true;
    notifyListeners();

    try {
      final response = await SrankBazaar.adsetHistoryPage();
      if (response != null && response.statusCode == 200) {
        final List<dynamic> adSetModelList = jsonDecode(response.body);
        _adsetHistoryPage = adSetModelList
            .map((json) => AdsetUploadResponseModel.fromJson(json))
            .toList();
      } else {
        if (kDebugMode) {
          print("failed_load_adset_history: ${response?.statusCode}".tr);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("error_making_request: $e".tr);
      }
    } finally {
      _adsetHistoryProgress = false;
      notifyListeners();
    }
  }
}
