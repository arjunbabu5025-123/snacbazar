import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../../main.dart';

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
          final hasInternet = status == InternetConnectionStatus.connected;

          if (_isConnected != hasInternet) {
            _isConnected = hasInternet;

            if (hasInternet) {
              _onConnected();
            } else {
              _onDisconnected();
            }

            notifyListeners();
          }
        });
  }

  void _onDisconnected() {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('no_internet_connection_icon'.tr),
        backgroundColor: Colors.red,
        duration: Duration(days: 1),
      ),
    );
  }

  void _onConnected() {
    rootScaffoldMessengerKey.currentState?.hideCurrentSnackBar();

    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('internet_connected'.tr),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    // 🔥 INTERNET AANE PAR FUNCTION
    onInternetRestored();
  }

  void onInternetRestored() {
    debugPrint("internet_restored".tr);
    // 🔽 yahan API sync, refresh, retry logic
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
