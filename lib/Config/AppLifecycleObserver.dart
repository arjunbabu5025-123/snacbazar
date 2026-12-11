// import 'package:dchs_flutter_beacon/dchs_flutter_beacon.dart';
// import 'package:flutter/widgets.dart';
// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/services.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// class AppLifecycleObserver with WidgetsBindingObserver {
//   final BeaconScannerService beaconScanner;
//
//   AppLifecycleObserver(this.beaconScanner);
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       beaconScanner.startScanning();
//     } else if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.inactive ||
//         state == AppLifecycleState.detached) {
//       beaconScanner.stopScanning();
//     }
//   }
// }
//
// class BeaconScannerService {
//   StreamSubscription<RangingResult>? _streamRanging;
//
//   final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   final androidDetails = const AndroidNotificationDetails(
//     'default_channel',
//     'Default Notifications',
//     channelDescription: 'Used for important notifications',
//     importance: Importance.max,
//     priority: Priority.high,
//   );
//
//   final iosDetails = const DarwinNotificationDetails(
//     presentAlert: true,
//     presentBadge: true,
//     presentSound: true,
//   );
//
//   late final notificationDetails = NotificationDetails(
//     android: androidDetails,
//     iOS: iosDetails,
//   );
//
//   BeaconScannerService() {
//     _initNotifications();
//   }
//
//   Future<void> _initNotifications() async {
//     const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const iosInit = DarwinInitializationSettings();
//     const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
//
//     await _flutterLocalNotificationsPlugin.initialize(initSettings);
//   }
//
//   Future<void> startScanning() async {
//     try {
//       await flutterBeacon.initializeScanning;
//
//       final bluetoothState = await flutterBeacon.bluetoothState;
//       final authorizationStatus = await flutterBeacon.authorizationStatus;
//       final locationServiceEnabled =
//       await flutterBeacon.checkLocationServicesIfEnabled;
//
//       if (bluetoothState != BluetoothState.stateOn) {
//         print("⚠️ Bluetooth OFF है, scan नहीं होगा");
//         return;
//       }
//
//       if (authorizationStatus != AuthorizationStatus.allowed) {
//         print("⚠️ Location permission नहीं मिली");
//         return;
//       }
//
//       if (!locationServiceEnabled) {
//         print("⚠️ Location service OFF है");
//         return;
//       }
//     } on PlatformException catch (e) {
//       print('❌ Beacon init error: $e');
//       return;
//     }
//
//     final regions = <Region>[];
//     if (Platform.isIOS) {
//       regions.add(Region(
//         identifier: 'Apple Airlocate',
//         proximityUUID: 'E2C56DB5-DFFB-48D2-B060-D0F5A71096E0',
//       ));
//     } else {
//       regions.add(Region(identifier: 'iBeacon'));
//     }
//
//     const targetUUID = '92EC6FD5-FC16-44CF-AFCE-A4B6D84530C5';
//
//     // Store last major-minor pair
//     String? _lastBeaconId;
//
//     _streamRanging = flutterBeacon.ranging(regions).listen((RangingResult result) async {
//       for (var beacon in result.beacons) {
//         // ✅ Match UUID check
//         if (beacon.proximityUUID.toUpperCase() == targetUUID.toUpperCase()) {
//
//           // create unique key from major-minor
//           final currentBeaconId = "${beacon.major}-${beacon.minor}";
//
//           // ✅ Notify only if different from last
//           if (_lastBeaconId != currentBeaconId) {
//             _lastBeaconId = currentBeaconId; // update last seen
//
//             print('✅ NEW BEACON -> UUID: ${beacon.proximityUUID}, Major: ${beacon.major}, Minor: ${beacon.minor}');
//
//             await _flutterLocalNotificationsPlugin.show(
//               DateTime.now().millisecondsSinceEpoch ~/ 1000,
//               'Beacon Received',
//               'UUID: ${beacon.proximityUUID}, Major: ${beacon.major}, Minor: ${beacon.minor}',
//               notificationDetails,
//             );
//           }
//         }
//       }
//     });
//
//
//     print("✅ Beacon scanning started");
//   }
//
//   void stopScanning() {
//     _streamRanging?.cancel();
//     _streamRanging = null;
//     print("🛑 Beacon scanning stopped");
//   }
// }
