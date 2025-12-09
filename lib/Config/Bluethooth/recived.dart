// // import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// //
// // class BeaconReceiver {
// //   void startScanning() {
// //     FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
// //
// //     FlutterBluePlus.scanResults.listen((results) {
// //       for (ScanResult r in results) {
// //         if (r.advertisementData.manufacturerData.isNotEmpty) {
// //           // Extract data
// //           final bytes = r.advertisementData.manufacturerData.values.first;
// //           final receivedMessage = String.fromCharCodes(bytes);
// //           print("📩 Received Message: $receivedMessage");
// //         }
// //       }
// //     });
// //   }
// //
// //   void stopScanning() {
// //     FlutterBluePlus.stopScan();
// //   }
// // }
//
// import 'package:flutter/material.dart';
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';
//
// class BeaconReceiverPage extends StatefulWidget {
//   @override
//   State<BeaconReceiverPage> createState() => _BeaconReceiverPageState();
// }
//
// class _BeaconReceiverPageState extends State<BeaconReceiverPage> {
//   String receivedMessage = "No data yet";
//
//   void startScanning() {
//     FlutterBluePlus.startScan(timeout: Duration(seconds: 10));
//
//     FlutterBluePlus.scanResults.listen((results) {
//       for (ScanResult r in results) {
//         if (r.advertisementData.manufacturerData.isNotEmpty) {
//           // manufacturerData निकालना
//           var raw = r.advertisementData.manufacturerData.values.first;
//           String message = String.fromCharCodes(raw);
//
//           setState(() {
//             receivedMessage = message;
//           });
//
//           print("📥 Received: $message");
//         }
//       }
//     });
//   }
//
//   void stopScanning() {
//     FlutterBluePlus.stopScan();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Beacon Receiver")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text("📡 Message: $receivedMessage"),
//             ElevatedButton(
//               onPressed: startScanning,
//               child: Text("🔍 Start Scanning"),
//             ),
//             ElevatedButton(
//               onPressed: stopScanning,
//               child: Text("🛑 Stop Scanning"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
