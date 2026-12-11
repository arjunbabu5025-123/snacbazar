// lib/StateManagement/HomePageStateProvider.dart
import 'package:flutter/material.dart';

class HomePageStateProvider extends ChangeNotifier {
  int _selectedTabIndex = 0;
  bool _isBannerLoaded = false;
  String _searchText = '';
  bool _showShowcase = true;

  int get selectedTabIndex => _selectedTabIndex;
  bool get isBannerLoaded => _isBannerLoaded;
  String get searchText => _searchText;
  bool get showShowcase => _showShowcase;

  void updateTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setBannerLoaded(bool value) {
    _isBannerLoaded = value;
    notifyListeners();
  }

  void updateSearchText(String text) {
    _searchText = text;
    notifyListeners();
  }

  void setShowShowcase(bool value) {
    _showShowcase = value;
    notifyListeners();
  }
}
