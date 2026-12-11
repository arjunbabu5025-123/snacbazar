import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import '../CustomWidget/CustomDivider.dart';
import '../StateManagement/HomeManagement.dart';

class AppSettings extends StatelessWidget {
  const AppSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('appSettings'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: 'selectLanguage'.tr,
                  Txtsize: 16,
                ),
                DropdownButton<String>(
                  value: Provider.of<LanguageProvider>(context)
                      .locale!
                      .languageCode, // ✅ Use provider value
                  elevation: 16,
                  style: const TextStyle(color: Colors.black),
                  underline: Container(
                    height: 2,
                    color: Colors.blue,
                  ),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      Locale newLocale;

                      switch (newValue) {
                        case 'en':
                          newLocale = const Locale('en', 'US');
                          break;
                        case 'hi':
                          newLocale = const Locale('hi', 'IN');
                          break;
                        // case 'ar':
                        //   newLocale = const Locale('ar', 'SA');
                        //   break;
                        default:
                          newLocale = const Locale('en', 'US');
                      }

                      // 🟢 Update using Provider
                      Provider.of<LanguageProvider>(context, listen: false)
                          .changeLanguage(newLocale);

                      // 🔵 Sync with GetX
                      Get.updateLocale(newLocale);
                    }
                  },
                  items: [
                    DropdownMenuItem(
                      value: 'en',
                      child: const Text(
                        "English",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'hi',
                      child: const Text(
                        "हिन्दी",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          const CustomDivider(),
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 8),
          //   child: Row(
          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //     children: [
          //       SranKText( TxtName: 'darkMode'.tr,Txtsize: 16,),
          //       Consumer<ThemeProvider>(
          //         builder: (context, themeProvider, child) {
          //           return Switch.adaptive(
          //             value: themeProvider.isDarkMode,
          //             onChanged: (value) {
          //               themeProvider.toggleTheme();
          //             },
          //           );
          //         },
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
