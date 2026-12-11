import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class InternetProvider with ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _hasInternet = true;
  bool get hasInternet => _hasInternet;

  void startListening(BuildContext context) {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final bool connected = results.any(
            (r) => r != ConnectivityResult.none,
      );

      if (connected != _hasInternet) {
        _hasInternet = connected;
        notifyListeners();

        if (!connected) {
          _onDisconnected(context);
        } else {
          _onConnected(context);
        }
      }
    });
  }

  void _onDisconnected(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ No Internet Connection'),
        backgroundColor: Colors.red,
        duration: Duration(days: 1),
      ),
    );
  }

  void _onConnected(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Internet Connected'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    // 🔥 INTERNET AANE PAR FUNCTION CALL
    onInternetRestored();
  }

  void onInternetRestored() {
    debugPrint("🌐 Internet restored → API call / Sync start");
    // yaha apna API call, sync, refresh logic likho
  }

  void disposeListener() {
    _subscription?.cancel();
  }
}
