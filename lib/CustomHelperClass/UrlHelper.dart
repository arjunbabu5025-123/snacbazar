import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../CustomWidget/AlertDialog.dart';

class UrlHelper {
  /// Generic confirm wrapper
  static void confirmAndRun({
    required BuildContext context,
    required Future<void> Function() action,
    required String title,
    required String message,
    String? customAsset,
  }) {
    showConfirmationDialog(
      customAsset:customAsset ,
      context: context,
      title: title,
      message: message,
      cancelButtonText: 'cancel'.tr,
      confirmButtonText: 'continue'.tr,
      onConfirm: () async {
        await action();
        if (context.mounted) {
          Navigator.pop(context); // ✅ run only when confirm pressed
        }
      },
    );
  }

  /// 🌐 Open Website
  static void openUrl(BuildContext context, String url) {
    confirmAndRun(
      customAsset: 'assets/2026A8A4-11B8-4A6C-844F-4FD26E3ADA5B.jpeg',
      context: context,
      title: "openUrl".tr,
      message: url,
      action: () async {
        if (!url.startsWith('http://') && !url.startsWith('https://')) {
          url = 'https://$url';
        }
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(
            uri,
            mode: Platform.isIOS
                ? LaunchMode.inAppWebView
                : LaunchMode.externalApplication,
          );
        } else {}
      },
    );
  }

  /// 📞 Phone Call
  static void call(BuildContext context, String phoneNumber) {
    confirmAndRun(
      customAsset: 'assets/questions.gif',
      context: context,
      title: "makeCall".tr,
      message: "callPrompt".tr,
      action: () async {
        final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {}
      },
    );
  }

  /// 💬 WhatsApp Message with Phone Number
  static void whatsapp(BuildContext context, String phoneNumber,
      {String message = ""}) {
    confirmAndRun(
      customAsset: 'assets/Whatsapp.gif',
      context: context,
      title: "sendWhatsApp".tr,
      message: "openWhatsAppPrompt".tr,
      action: () async {
        String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
        if (cleaned.length != 10) {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
                content: Text("invalidPhoneNumber".tr)),
          );
          return;
        }
        String finalNumber = "91$cleaned";
        Uri uri;
        if (Platform.isIOS) {
          uri = Uri.parse(
              "https://wa.me/$finalNumber?text=${Uri.encodeComponent(message)}");
        } else {
          uri = Uri.parse(
              "whatsapp://send?phone=$finalNumber&text=${Uri.encodeComponent(message)}");
        }
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text("couldNotOpenWhatsApp".tr)),
          );
        }
      },
    );
  }

  /// 📧 Email
  static void email(BuildContext context, String emailAddress,
      {String subject = "", String body = ""}) {
    confirmAndRun(
      customAsset: 'assets/Gmail Button.gif',
      context: context,
      title: "sendEmail".tr,
      message: "sendEmailPrompt".tr,
      action: () async {
        final Uri uri = Uri(
          scheme: 'mailto',
          path: emailAddress,
          query:
              "subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}",
        );
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {}
      },
    );
  }

  /// 📍 Open Location with Lat/Long
  static void mapWithLatLong(
      BuildContext context, String latitude, String longitude) {
    confirmAndRun(
      customAsset:  Platform.isIOS? "assets/apple_maps.png":"assets/android_maps.png",
      context: context,
      title: "openLocation".tr,
      message: "openMapPrompt".tr,
      action: () async {
        final Uri uri = Platform.isIOS
            ? Uri.parse("http://maps.apple.com/?ll=$latitude,$longitude")
            : Uri.parse("geo:$latitude,$longitude?q=$latitude,$longitude");

        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw 'couldNotLaunch $uri'.tr;
        }
      },
    );
  }

  /// 📍 Open Location with Query
  static void map(BuildContext context, String query) {
    confirmAndRun(
      customAsset:  Platform.isIOS? "assets/apple_maps.png":"assets/android_maps.png",
      context: context,
      title: "openMap".tr,
      message: "searchInMaps".tr,
      action: () async {
        Uri uri;
        if (Platform.isIOS) {
          uri = Uri.parse(
              "http://maps.apple.com/?q=${Uri.encodeComponent(query)}");
        } else {
          uri = Uri.parse(
              "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}");
        }

        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {}
      },
    );
  }
}
