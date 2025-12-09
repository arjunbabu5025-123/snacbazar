import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../Comptech.dart';
import '../../../Model/Dynamic/LikeResponse.dart';

class LikeProvider with ChangeNotifier {
  final Map<String, LikeResponse> _likes = {}; // businessId → LikeResponse

  Map<String, LikeResponse> get likes => _likes;


  Future<void> fetchLike(String businessId) async {
    try {
      final response = await SrankBazaar.likeFetchBusiness(
        businessId,
        mode: true, // status mode
      );
      if (response != null && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        final likeResponse = LikeResponse.fromJson(decoded);
        _likes[businessId] = likeResponse;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching like for $businessId: $e");
    }
  }


  Future<void> toggleLike(String businessId) async {
    try {
      final response = await SrankBazaar.likeFetchBusiness(
        businessId,
        mode: false, // toggle mode
      );
      if (response != null && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        final likeResponse = LikeResponse.fromJson(decoded);
        _likes[businessId] = likeResponse;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error toggling like for $businessId: $e");
    }
  }

  bool isLiked(String businessId) {
    return _likes[businessId]?.likedByMe ?? false;
  }

  int likeCount(String businessId) {
    return _likes[businessId]?.likeCount ?? 0;
  }
}
