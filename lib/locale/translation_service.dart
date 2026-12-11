import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'lang/ar.dart';
import 'lang/en_US.dart';
import 'lang/hi.dart';

class TranslationService extends Translations {
  static Locale? get locale => Get.deviceLocale;
  static const fallbackLocale = Locale('en', 'US');
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': en_US,
        'hi': hi,
        // 'ar': ar,
      };
}
