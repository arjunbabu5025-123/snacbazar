import 'package:flutter/material.dart';
import '../Database/DBHelper.dart';
import '../Model/Dynamic/Category.dart';
import '../SrankBazaar.dart';
import '../utils/json_parsers.dart';

class SubCategory with ChangeNotifier {
  static const String _cacheKey = 'subcategories_master';
  static const Duration _cacheTtl = Duration(hours: 6);

  List<Category> _subCategory = [];
  List<Category> get subCategory => _subCategory;
  Future<void>? _inFlightFetch;

  Future<void> fetchCategory({bool forceRefresh = false}) {
    if (!forceRefresh && _subCategory.isNotEmpty) {
      return Future<void>.value();
    }
    if (_inFlightFetch != null) {
      return _inFlightFetch!;
    }
    final future = _performFetchCategory(forceRefresh: forceRefresh);
    _inFlightFetch = future;
    future.whenComplete(() {
      if (identical(_inFlightFetch, future)) {
        _inFlightFetch = null;
      }
    });
    return future;
  }

  Future<void> _performFetchCategory({bool forceRefresh = false}) async {
    try {
      if (!forceRefresh) {
        final cached = await DBHelper.getInstance.getApiCache(
          _cacheKey,
          maxAge: _cacheTtl,
        );
        if (cached != null && cached.isNotEmpty) {
          _subCategory = await parseJsonPayload(cached, parseSortedCategoryList);
          notifyListeners();
          return;
        }
      }

      final response = await SrankBazaar.subCategory();
      if (response != null && response.statusCode == 200) {
        _subCategory =
            await parseJsonPayload(response.body, parseSortedCategoryList);
        await DBHelper.getInstance.saveApiCache(_cacheKey, response.body);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }

  final List<Category> _subCategoryFilter = [];
  List<Category> get subCategoryFilter => _subCategoryFilter;

  List<Category> subCategoryFilterFun(String id) {
    return _subCategory.where((item) => item.parentCategory == id).toList();
  }
}
