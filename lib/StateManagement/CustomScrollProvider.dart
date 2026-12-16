import 'dart:convert';

import 'package:flutter/material.dart';

import '../Model/Dynamic/BusinessImage.dart';
import '../Model/Dynamic/CampaignRecordModel.dart';
import '../SrankBazaar.dart';

class ScrollStateProvider extends ChangeNotifier {
  CampaignRecordResponse? campaignData;
  bool isLoading = false;

  Future<void> fetchCampaignData(String businessId) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await SrankBazaar.campaignRecord(businessId);

      if (response != null && response.statusCode == 200) {
        final data = json.decode(response.body);
        campaignData = CampaignRecordResponse.fromJson(data);
      } else {
        throw Exception('Failed to load campaigns');
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  final ScrollController scrollController = ScrollController();
  bool showTitle = false;

  ScrollStateProvider() {
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.offset > 150 && !showTitle) {
      showTitle = true;
      notifyListeners();
    } else if (scrollController.offset <= 150 && showTitle) {
      showTitle = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  List<ReviewModel> _reviewModelMess = [];
  List<ReviewModel> get reviewModelMess => _reviewModelMess;

  Future<void> reviewModelMessFun(String id) async {
    try {
      final response = await SrankBazaar.businessRatingMessage(id);
      if (response != null && response.statusCode == 200) {
        final List<dynamic> chatlist = jsonDecode(response.body);
        _reviewModelMess =
            chatlist.map((json) => ReviewModel.fromJson(json)).toList();
        notifyListeners();
      } else {
        debugPrint("Failed to load digital posters: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }

  RatingCounts _reviewCount =
      RatingCounts(zero: 0, one: 0, two: 0, three: 0, four: 0, five: 0);
  RatingCounts get reviewCount => _reviewCount;

  Future<void> reviewCountFun(String id) async {
    try {
      final response = await SrankBazaar.businessRating(
          id); // replace with actual business ID
      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final ratingData = jsonData['ratingCounts'];
        _reviewCount = RatingCounts.fromJson(ratingData);
        notifyListeners();
      } else {
        debugPrint("Failed to load rating counts: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching rating counts: $e");
    }
  }

  bool _showAllReviews = false;

  bool get showAllReviews => _showAllReviews;

  void toggleShowAll() {
    _showAllReviews = !_showAllReviews;
    notifyListeners();
  }

  void reset() {
    _showAllReviews = false;
    notifyListeners();
  }
}
