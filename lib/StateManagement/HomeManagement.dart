

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/bittudev.dart';




class LanguageProvider with ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  LanguageProvider() {
    // constructor में सीधे notifyListeners() मत बुलाओ
    _init();
  }

  void _init() {
    // build पूरा होने के बाद language load करो
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSavedLanguage();
    });
  }

  Future<void> _loadSavedLanguage() async {
    final savedLang = UserRepository.getLanguage(); // e.g., 'hi'

    if (savedLang != null) {
      switch (savedLang) {
        case 'hi':
          _locale = const Locale('hi', 'IN');
          break;
        case 'ar':
          _locale = const Locale('ar', 'SA');
          break;
        default:
          _locale = const Locale('en', 'US');
      }
    } else {
      _locale = const Locale('en', 'US'); // fallback
    }

    // ये safe है क्योंकि अब build पूरा हो चुका होगा
    Get.updateLocale(_locale!);
    notifyListeners();
  }

  void changeLanguage(Locale newLocale) {
    _locale = newLocale;
    UserRepository.setLanguage(newLocale.languageCode);

    Get.updateLocale(newLocale);
    notifyListeners();
  }
}



