// notification_provider.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import '../Model/EnquiryNotification.dart';
import '../Model/NotificationPrivateModel.dart';
import '../Model/NotificationPublicModel.dart';


enum NotificationType { public, private, enquiry }

class NotificationProvider extends ChangeNotifier {



  bool _isLoading = false;
  String? _errorMessage;
  SrankBazaarStats? _stats;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SrankBazaarStats? get stats => _stats;

  Future<void> fetchStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await SrankBazaar.NotificationPublic();

      if (response!.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        _stats = SrankBazaarStats.fromJson(jsonMap);
      } else {
        _errorMessage = 'Failed with status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Exception: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearStats() {
    _stats = null;
    notifyListeners();
  }



  List<AppNotification> _notifications = [];


  List<AppNotification> get notifications => _notifications;

  Future<void> fetchPrivateNotifications() async {
    notifyListeners();

    try {
      final response = await SrankBazaar.NotificationPrivate(); // API call

      if (response!.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final parsed = AppNotificationResponse.fromJson(jsonData);
        _notifications = parsed.notifications;
      } else {
        _errorMessage = 'Failed with status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error occurred: $e';
    }
    notifyListeners();
  }


  List<EnquiryNotificationModel> _enquiries = [];
  List<EnquiryNotificationModel> get enquiries => _enquiries;

  Future<void> fetchEnquiryNotifications() async {
    try {
      final response = await SrankBazaar.NotificationEnquiry();

      if (response!.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        _enquiries = jsonList
            .map((item) => EnquiryNotificationModel.fromJson(item))
            .toList();
      } else {
        _errorMessage = 'Failed with status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error occurred: $e';
    }
    notifyListeners();
  }











}
