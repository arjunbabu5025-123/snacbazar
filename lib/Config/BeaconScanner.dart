// import 'dart:async';
// import 'dart:io';
// import 'package:dchs_flutter_beacon/dchs_flutter_beacon.dart';
// import 'package:flutter/services.dart';
//
// class BeaconScanner {
//   StreamSubscription<RangingResult>? _streamRanging;
//
//   /// Initialize and start scanning
//   Future<void> startScanning() async {
//     try {
//       // Manual initialization
//       await flutterBeacon.initializeScanning;
//
//       // Automatic check & init
//       await flutterBeacon.initializeAndCheckScanning;
//     } on PlatformException catch (e) {
//       print("Beacon init error: ${e.message}");
//       return;
//     }
//
//     final regions = <Region>[];
//
//     if (Platform.isIOS) {
//       // iOS requires identifier + proximityUUID
//       regions.add(Region(
//         identifier: 'Apple Airlocate',
//         proximityUUID: 'E2C56DB5-DFFB-48D2-B060-D0F5A71096E0',
//       ));
//     } else {
//       // Android allows scanning all UUIDs
//       regions.add(Region(identifier: 'iBeacon'));
//     }
//
//     _streamRanging = flutterBeacon.ranging(regions).listen((RangingResult result) {
//       for (var beacon in result.beacons) {
//         print("UUID: ${beacon.proximityUUID}");
//         print("Minor: ${beacon.minor}");
//         print("Major: ${beacon.major}");
//         print("RSSI: ${beacon.rssi}");
//       }
//     });
//   }
//
//   /// Stop scanning
//   Future<void> stopScanning() async {
//     await _streamRanging?.cancel();
//     _streamRanging = null;
//   }
//
//   /// Dispose (for Provider/GetX or Stateful widget cleanup)
//   void dispose() {
//     stopScanning();
//   }
// }
