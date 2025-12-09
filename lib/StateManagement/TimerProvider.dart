import 'dart:async';
import 'package:flutter/material.dart';

class TimerProvider with ChangeNotifier {
  int _remainingTime = 59;

  Timer? _timer;

  int get remainingTime => _remainingTime;

  bool get isTimerActive => _timer != null;

  void startTimer() {
    _remainingTime = 59;
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        _remainingTime--;
        notifyListeners();
      } else {
        _timer?.cancel();
        notifyListeners();
      }
    });
  }

  void resendOTP() {
    startTimer(); // Restart the timer when OTP is resent
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
