import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../CustomWidget/ProgressBarCustom.dart';


class LoginState with ChangeNotifier {
  final progress = Progressbar();




  // Page view properties
  int _currentIndex = 0;
  late final PageController _pageController;
  Timer? _timer;
  bool _isAutoScrollStarted = false;

  // Getters
  int get currentIndex => _currentIndex;
  PageController get pageController => _pageController;

  bool get isAutoScrollStarted => _isAutoScrollStarted;

  LoginState() {
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();

    super.dispose();
  }

  void updateIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void startAutoScroll(List listOfItems) {
    if (_isAutoScrollStarted) return;
    _isAutoScrollStarted = true;

    Future.delayed(const Duration(seconds: 1), () {
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (_currentIndex < listOfItems.length - 1) {
          _currentIndex++;
          if (_pageController.hasClients) {
            _pageController.animateToPage(
              _currentIndex,
              duration: const Duration(milliseconds: 500),
              curve: Curves.ease,
            );
          }
          notifyListeners();
        } else {
          _timer?.cancel();
        }
      });
    });
  }
}
