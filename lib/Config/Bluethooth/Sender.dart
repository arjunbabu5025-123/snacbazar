// // import 'dart:typed_data';
// // import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
// //
// // class BeaconSender {
// //   final AdvertiseData advertiseData;
// //   final AdvertiseSettings advertiseSettings;
// //
// //   BeaconSender(String message)
// //       : advertiseData = AdvertiseData(
// //     localName: "MyBeaconDevice",
// //     serviceUuid: "12345678-1234-5678-1234-56789abcdef0",
// //     manufacturerId: 1234,
// //     manufacturerData: Uint8List.fromList(message.codeUnits), // string → bytes
// //     includeDeviceName: true,
// //   ),
// //         advertiseSettings = AdvertiseSettings(
// //           advertiseMode: AdvertiseMode.advertiseModeLowLatency,
// //           txPowerLevel: AdvertiseTxPower.advertiseTxPowerHigh,
// //           timeout: 0,
// //         );
// //
// //   Future<void> start() async {
// //     final blePeripheral = FlutterBlePeripheral();
// //     await blePeripheral.start(advertiseData: advertiseData, advertiseSettings: advertiseSettings);
// //     print("📡 Started Advertising: ${String.fromCharCodes(advertiseData.manufacturerData!)}");
// //   }
// //
// //   Future<void> stop() async {
// //     final blePeripheral = FlutterBlePeripheral();
// //     await blePeripheral.stop();
// //     print("🛑 Stopped Advertising");
// //   }
// // }
//
//
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
//
// class BeaconSenderPage extends StatefulWidget {
//   @override
//   State<BeaconSenderPage> createState() => _BeaconSenderPageState();
// }
//
// class _BeaconSenderPageState extends State<BeaconSenderPage> {
//   final FlutterBlePeripheral blePeripheral = FlutterBlePeripheral();
//
//   void startAdvertising(String message) async {
//     // String → Uint8List
//     Uint8List manufacturerData = Uint8List.fromList(message.codeUnits);
//
//     AdvertiseData data = AdvertiseData(
//       manufacturerId: 1234, // कोई random int दे सकते हैं
//       manufacturerData: manufacturerData,
//       includeDeviceName: true,
//       localName: "MyBeacon",
//     );
//
//     await blePeripheral.start(advertiseData: data);
//     print("✅ Advertising started with message: $message");
//   }
//
//   void stopAdvertising() async {
//     await blePeripheral.stop();
//     print("🛑 Advertising stopped");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Beacon Sender")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               onPressed: () => startAdvertising("Hello_Device"),
//               child: Text("📡 Start Advertising"),
//             ),
//             ElevatedButton(
//               onPressed: stopAdvertising,
//               child: Text("🛑 Stop Advertising"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
