import 'dart:convert';

import 'package:flutter/foundation.dart' hide Category;

import '../Adset/Model/AdSetModelPrice.dart';
import '../Adset/Model/AdsetUploadResponseModel.dart';
import '../HRMS/Backend/Model/JobSeeker.dart';
import '../Model/Dynamic/BusinessProfile.dart';
import '../Model/Dynamic/Category.dart';
import '../Model/Dynamic/DefaultBanner.dart';
import '../Model/Dynamic/OfferProduct.dart';

const int _isolateThresholdBytes = 16 * 1024;

/// Runs [parser] on a background isolate only when payload size justifies spawn overhead.
Future<T> parseJsonPayload<T>(
  String body,
  T Function(String raw) parser,
) async {
  if (body.length < _isolateThresholdBytes) {
    return parser(body);
  }
  return compute<String, T>(parser, body);
}

Set<BusinessProfile> parseBusinessProfileSet(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) => BusinessProfile.fromJson(json as Map<String, dynamic>))
      .toSet();
}

List<BusinessProfile> parseBusinessProfileList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) => BusinessProfile.fromJson(json as Map<String, dynamic>))
      .toList();
}

List<Category> parseSortedCategoryList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  final parsed = list
      .map((json) => Category.fromJson(json as Map<String, dynamic>))
      .toList();
  parsed.sort((a, b) => a.categoryName.compareTo(b.categoryName));
  return parsed;
}

List<Category> parseCategoryList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) => Category.fromJson(json as Map<String, dynamic>))
      .toList();
}

List<String> parseStringList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return List<String>.from(list);
}

List<DefaultBanner> parseDefaultBannerList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) => DefaultBanner.fromJson(json as Map<String, dynamic>))
      .toList();
}

List<Product> parseOfferProducts(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  final products = list
      .map((json) => Product.fromJson(json as Map<String, dynamic>))
      .toList();
  products.sort((a, b) => b.productDiscount.compareTo(a.productDiscount));
  return products;
}

List<JobModel> parseJobList(String body) {
  final Map<String, dynamic> decoded = jsonDecode(body) as Map<String, dynamic>;
  if (decoded['status'] == true && decoded['data'] is List) {
    return (decoded['data'] as List)
        .map((item) => JobModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
  return <JobModel>[];
}

List<AdSetModelPrice> parseAdsetPriceList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) => AdSetModelPrice.fromJson(json as Map<String, dynamic>))
      .toList();
}

List<AdsetUploadResponseModel> parseAdsetHistoryList(String body) {
  final List<dynamic> list = jsonDecode(body) as List<dynamic>;
  return list
      .map((json) =>
          AdsetUploadResponseModel.fromJson(json as Map<String, dynamic>))
      .toList();
}
