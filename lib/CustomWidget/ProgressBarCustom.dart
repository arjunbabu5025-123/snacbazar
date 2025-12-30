import 'package:lottie/lottie.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:srankbazaar/Comptech.dart';

class Progressbar {
  static bool _isShowing = false;

  void show() {
    if (_isShowing) return; // prevent multiple dialogs

    _isShowing = true;

    Get.dialog(
      Center(
        child: SizedBox(
          height: 100,
          width: 100,
          child: Platform.isIOS
              ? const CupertinoActivityIndicator(radius: 20)
              : Lottie.asset('assets/lottie/loder.json'),
        ),
      ),
      barrierDismissible: false,
    );

    // ⏱ Auto close after 5 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (_isShowing && (Get.isDialogOpen ?? false)) {
        hide();
        debugPrint("⏱ Progress auto-closed after 5 seconds");
      }
    });
  }

  void hide() {
    if (_isShowing && (Get.isDialogOpen ?? false)) {
      Get.back();
      _isShowing = false;
    }
  }
}


class PlatformProgress extends StatelessWidget {
  final double size;
  final double height;
  final double width;
  const PlatformProgress(
      {super.key, this.size = 20, this.height = 100, this.width = 100});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Platform.isIOS
          ? CupertinoActivityIndicator(
              radius: 20,
            )
          : Lottie.asset('assets/lottie/loder.json'),
    );
  }
}
