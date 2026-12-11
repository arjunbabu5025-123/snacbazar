import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

bool isValidEmail(String? email) {
  if (email == null || email.trim().isEmpty) return false;

  final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
  return emailRegex.hasMatch(email.trim());
}

Future<String> getDeviceInfoString() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

  try {
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return '''
Device: ${androidInfo.model}
Manufacturer: ${androidInfo.manufacturer}
Brand: ${androidInfo.brand}
Android Version: ${androidInfo.version.release} (SDK ${androidInfo.version.sdkInt})
ID: ${androidInfo.id}
Physical Device: ${androidInfo.isPhysicalDevice}
''';
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return '''
Device: ${iosInfo.name} (${iosInfo.model})
System: ${iosInfo.systemName} ${iosInfo.systemVersion}
Identifier: ${iosInfo.identifierForVendor}
Physical Device: ${iosInfo.isPhysicalDevice}
''';
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Optional: Platform-specific info for desktop
      return "desktop_device_detected".tr;
    } else {
      return "unknown_platform".tr;
    }
  } catch (e) {
    return "failed_to_get_device_info $e".tr;
  }
}
