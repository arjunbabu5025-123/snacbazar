import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferHelper {
  static const Map<String, int> _pointRequirementsBanner = {
    '1_Month_Banner': 500,
    '3_Month_Banner': 1200,
    '6_Month_Banner': 2200,
    'Referral_Bonanza': 10,
    'Lottery': 500,
  };
  static const Map<String, int> _pointRequirementsUser = {
    'Referral_Bonanza': 10,
    'Lottery': 500,
  };

  static String purposeBanner(int coin) {
    try {
      // पहले matching key निकालना
      final match = _pointRequirementsBanner.entries.firstWhere(
        (entry) => entry.value == coin,
      );
      return match.key;
    } catch (e) {
      // अगर नहीं मिला तो fallback
      return 'Unknown Purpose';
    }
  }

  static String purposeUser(int coin) {
    try {
      final match = _pointRequirementsUser.entries.firstWhere(
        (entry) => entry.value == coin,
      );
      return match.key;
    } catch (e) {
      // अगर नहीं मिला तो fallback
      return 'Unknown Purpose';
    }
  }

  static Future<void> shareRefer(
      BuildContext context, String type, String referCode) async {
    String textToShare = """
🚀 SrankBazaar से जुड़ें और अपने बिज़नेस को नए ग्राहकों तक पहुँचाएँ!  
✨ Special Offer: अभी Sign up करें और ₹500 का bonus पाएं!  

👉 यहाँ से Join करें: https://srankbazaar.com/registration?refer_code=$referCode
""";

    // 🔹 Load image from assets
    final byteData = await rootBundle.load('assets/images/dollar.png');
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/refer_banner.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());

    switch (type) {
      case "whatsapp":
        final text = Uri.encodeComponent(textToShare);
        final whatsappUrl = Uri.parse("https://wa.me/?text=$text");
        if (await canLaunchUrl(whatsappUrl)) {
          await launchUrl(
            whatsappUrl,
            mode: LaunchMode.externalApplication,
          );
        } else {
          final box = context.findRenderObject() as RenderBox?;
          await Share.shareXFiles(
            [XFile(file.path)],
            text: textToShare,
            sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
          );
        }

        break;

      case "facebook":
        final fbUrl =
            "https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent("https://srankbazaar.com/registration?refer_code=$referCode")}";
        if (await canLaunchUrl(Uri.parse(fbUrl))) {
          await launchUrl(Uri.parse(fbUrl),
              mode: LaunchMode.externalApplication);
        } else {
          await Share.shareXFiles([XFile(file.path)], text: textToShare);
        }
        break;

      case "instagram":
        // Instagram पर direct text share नहीं होता, केवल image जा सकता है
        await Share.shareXFiles([XFile(file.path)], text: textToShare);
        break;

      case "sms":
        final smsBody = Uri.encodeComponent(textToShare);
        String smsUrl;
        if (Platform.isIOS) {
          smsUrl = "sms:&body=$smsBody"; // iOS format
        } else {
          smsUrl = "sms:?body=$smsBody"; // Android format
        }
        if (await canLaunchUrl(Uri.parse(smsUrl))) {
          await launchUrl(Uri.parse(smsUrl));
        } else {
          await Share.shareXFiles([XFile(file.path)], text: textToShare);
        }
        break;

      case 'share':
        await Share.shareXFiles([XFile(file.path)],
            text: textToShare,
            sharePositionOrigin: const Rect.fromLTWH(0, 0, 120, 120));
        break;

      default:
        await Share.shareXFiles([XFile(file.path)],
            text: textToShare,
            sharePositionOrigin: const Rect.fromLTWH(0, 0, 120, 120));
        break;
    }
  }

  static Future<void> sharePoster(
    String mess,
    BuildContext context,
    ScreenshotController controller,
  ) async {
    try {
      final bytes = await controller.capture();
      if (bytes == null) {
        print("Screenshot capture failed!");
        return;
      }

      // SAVE FILE
      final dir = await getTemporaryDirectory();
      final path =
          "${dir.path}/visiting_${DateTime.now().millisecondsSinceEpoch}.png";
      final file = File(path);
      await file.writeAsBytes(bytes); // <--- MOST IMPORTANT

      RenderBox? box;
      final renderObj = context.findRenderObject();
      if (renderObj is RenderBox) box = renderObj;

      final params = ShareParams(
        text: mess,
        files: [XFile(file.path)],
        sharePositionOrigin: box != null
            ? box.localToGlobal(Offset.zero) & box.size
            : const Rect.fromLTWH(0, 0, 200, 200),
      );

      await SharePlus.instance.share(params);
    } catch (e) {
      print("SHARE ERROR: $e");
    }
  }
}
