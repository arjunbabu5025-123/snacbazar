import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:srankbazaar/Comptech.dart';

class Progressbar {
  void show() {
    Get.dialog(
      Center(
        child: SizedBox(
          height: 100,
          width: 100,
          child: Platform.isIOS
              ? CupertinoActivityIndicator(
                  radius: 20,
                )
              : Lottie.asset('assets/lottie/loder.json'),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Hide progress dialog using Get.back
  void hide() {
    if (Get.isDialogOpen ?? false) {
      Get.back(); // Closes the dialog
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
