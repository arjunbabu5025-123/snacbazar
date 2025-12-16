import 'dart:async';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class InternetService extends ChangeNotifier {
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  late StreamSubscription<InternetConnectionStatus> _subscription;

  InternetService() {
    _initialize();
  }

  void _initialize() {
    _subscription =
        InternetConnectionChecker.instance.onStatusChange.listen((status) {
      bool hasInternet = status == InternetConnectionStatus.connected;
      if (_isConnected != hasInternet) {
        _isConnected = hasInternet;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
