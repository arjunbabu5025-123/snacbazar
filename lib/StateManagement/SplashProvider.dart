import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:srankbazaar/UserRepository.dart';

class SplashScreenState with ChangeNotifier {
  Future<bool> checkLoginStatus() async {
    await _details();
    return UserRepository.getSUID() != null;
  }

  Future<void> _details() async {
    await [
      Permission.location,
      Permission.notification,
    ].request();
  }
  // permissioncheck() async{
  //   await Permission.bluetoothScan.request();
  //   await Permission.bluetoothConnect.request();
  //   await Permission.locationWhenInUse.request();
  //
  //   Map<Permission, PermissionStatus> statuses = await [
  //     Permission.bluetooth,
  //   ].request();
  // }
}
