import 'dart:convert';
import 'package:flutter/material.dart';
import '../Model/Dynamic/Category.dart';
import '../SrankBazaar.dart';

class SubCategory with ChangeNotifier {
  List<Category> _subCategory = [];
  List<Category> get subCategory => _subCategory;

  Future<void> fetchCategory() async {
    try {
      final response =
          await SrankBazaar.subCategory(); // Fetch the JSON response
      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryList = jsonDecode(response.body);
        _subCategory =
            categoryList.map((json) => Category.fromJson(json)).toList();
        _subCategory.sort((a, b) => a.categoryName.compareTo(b.categoryName));
        notifyListeners();
      } else {
        ("Failed to load categories: ${response!.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
    }
  }

  final List<Category> _subCategoryFilter = [];
  List<Category> get subCategoryFilter => _subCategoryFilter;

  List<Category> subCategoryFilterFun(String id) {
    return _subCategory.where((item) => item.parentCategory == id).toList();
  }
}
