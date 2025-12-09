import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/UserRepository.dart';

class BottomNavBarProvider with ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  Future<void> setIndex(int index) async {
    HapticFeedback.lightImpact();
    if (index == 2) {
      return;
    }
    if (index == 4) {
      if (UserRepository.getSUID() == null) {
        Get.toNamed("/login"); // 🚀 Go to login page
      } else {
        _selectedIndex = index;
        notifyListeners();
      }
    } else {
      _selectedIndex = index;
      notifyListeners();
    }
  }
}

class MessageCountProvider with ChangeNotifier {
  int _messageCount = 0;

  int get messageCount => _messageCount;

  void updateMessageCount(int count) {
    _messageCount = count;
    notifyListeners(); // Notify listeners when the message count changes
  }
}

class NotificationCountProvider with ChangeNotifier {
  int _notificationCount = 0;

  int get notificationCount => _notificationCount;

  void updateNotificationCount(int count) {
    _notificationCount = count;
    notifyListeners(); // Notify listeners when the notification count changes
  }
}
