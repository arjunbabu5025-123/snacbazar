import 'package:flutter/foundation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../Database/DBHelper.dart';
import '../../SrankBazaar.dart';
import '../../utils/json_parsers.dart';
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

  static const String _priceCacheKey = 'adset_prices';
  static const Duration _priceCacheTtl = Duration(hours: 6);

  List<AdSetModelPrice> _adSetModelPrice = [];
  List<AdSetModelPrice> get adSetModelPrice => _adSetModelPrice;
  Future<void>? _inFlightAdsetPrice;

  Future<void> fetchAdsetPrice({bool forceRefresh = false}) {
    if (!forceRefresh && _adSetModelPrice.isNotEmpty) {
      return Future<void>.value();
    }
    if (_inFlightAdsetPrice != null) {
      return _inFlightAdsetPrice!;
    }
    final future = _performFetchAdsetPrice(forceRefresh: forceRefresh);
    _inFlightAdsetPrice = future;
    future.whenComplete(() {
      if (identical(_inFlightAdsetPrice, future)) {
        _inFlightAdsetPrice = null;
      }
    });
    return future;
  }

  Future<void> _performFetchAdsetPrice({bool forceRefresh = false}) async {
    try {
      if (!forceRefresh) {
        final cached = await DBHelper.getInstance.getApiCache(
          _priceCacheKey,
          maxAge: _priceCacheTtl,
        );
        if (cached != null && cached.isNotEmpty) {
          _adSetModelPrice =
              await parseJsonPayload(cached, parseAdsetPriceList);
          notifyListeners();
          return;
        }
      }

      final response =
          await SrankBazaar.adSetPrice(); // Fetch the JSON response

      if (response != null && response.statusCode == 200) {
        _adSetModelPrice =
            await parseJsonPayload(response.body, parseAdsetPriceList);
        await DBHelper.getInstance.saveApiCache(_priceCacheKey, response.body);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("error_making_request: $e");
      }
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
        _adsetHistoryPage =
            await parseJsonPayload(response.body, parseAdsetHistoryList);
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
