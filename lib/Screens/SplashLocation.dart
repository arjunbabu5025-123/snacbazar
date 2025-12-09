// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:iconsax/iconsax.dart';
// import 'package:srankbazaar/Screens/MainHome.dart';
// import '../StateManagement/AdressProvider.dart';
//
// class SplashLocation extends StatefulWidget {
//   const SplashLocation({super.key});
//
//   @override
//   State<SplashLocation> createState() => _SplashLocationState();
// }
//
// class _SplashLocationState extends State<SplashLocation> with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   late Animation<double> _leftAnimation;
//   late Animation<double> _topAnimation;
//
//   bool _animationsInitialized = false;
//   bool _hasNavigated = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//
//     WidgetsBinding.instance.addPostFrameCallback((_) => _initializeAnimations());
//   }
//
//   void _initializeAnimations() {
//     final size = MediaQuery.of(context).size;
//     final startLeft = size.width / 2 - 15;
//     final startTop = size.height / 2 - 40;
//
//     _leftAnimation = Tween<double>(begin: startLeft, end: 20.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//     _topAnimation = Tween<double>(begin: startTop, end: 60.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//
//     setState(() => _animationsInitialized = true);
//
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted) _controller.forward();
//     });
//
//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed && !_hasNavigated) {
//         _hasNavigated = true;
//         Get.offNamed('/homeMain');
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final addressProvider = Provider.of<AddressProvider>(context, listen: false);
//     final lat = addressProvider.position?.latitude ?? 0.0;
//     final lon = addressProvider.position?.longitude ?? 0.0;
//
//     return Scaffold(
//       backgroundColor: Colors.green.shade50,
//       body: Stack(
//         children: [
//           /// Background Map
//           FlutterMap(
//             options: MapOptions(center: LatLng(lat, lon), zoom: 17.0),
//             children: [
//               TileLayer(
//                 urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
//                 subdomains: ['a', 'b', 'c'],
//                 userAgentPackageName: 'com.example.app',
//               ),
//               MarkerLayer(
//                 markers: [
//                   Marker(point: LatLng(lat, lon), child: const SizedBox()),
//                 ],
//               ),
//             ],
//           ),
//
//           /// Animated Location Icon
//           if (_animationsInitialized)
//             AnimatedBuilder(
//               animation: _controller,
//               builder: (context, child) {
//                 return Positioned(
//                   left: _leftAnimation.value,
//                   top: _topAnimation.value,
//                   child: const Hero(
//                     tag: 'locationIcon',
//                     child: Icon(Iconsax.location5, color: Colors.grey, size: 30),
//                   ),
//                 );
//               },
//             ),
//
//           /// Address Display
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.only(top: 300),
//               child: Consumer<AddressProvider>(
//                 builder: (context, provider, _) {
//                   final placemark = provider.placemark;
//                   if (placemark == null) {
//                     return const Text(
//                       "Loading your address...",
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                       textAlign: TextAlign.center,
//                     );
//                   }
//
//                   final parts = [
//                     placemark.subLocality,
//                     placemark.locality,
//                     placemark.administrativeArea,
//                     placemark.postalCode
//                   ].where((e) => e != null && e!.isNotEmpty).map((e) => e!).toList();
//
//                   final firstLine = parts.isNotEmpty ? parts.first : "";
//                   final secondLine = parts.length > 1 ? parts.sublist(1).join(', ') : "";
//
//                   return RichText(
//                     textAlign: TextAlign.center,
//                     text: TextSpan(
//                       children: [
//                         TextSpan(
//                           text: firstLine,
//                           style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const TextSpan(text: "\n", style: TextStyle(fontSize: 4)),
//                         TextSpan(
//                           text: secondLine,
//                           style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.w800,
//                             color: Colors.black87,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:provider/provider.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:iconsax/iconsax.dart';
// import '../StateManagement/AdressProvider.dart';
//
// class SplashLocation extends StatefulWidget {
//   const SplashLocation({super.key});
//
//   @override
//   State<SplashLocation> createState() => _SplashLocationState();
// }
//
// class _SplashLocationState extends State<SplashLocation> with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   late Animation<double> _leftAnimation;
//   late Animation<double> _topAnimation;
//   GoogleMapController? _mapController;
//
//   bool _animationsInitialized = false;
//   bool _hasNavigated = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       duration: const Duration(seconds: 1),
//       vsync: this,
//     );
//
//     WidgetsBinding.instance.addPostFrameCallback((_) => _initializeAnimations());
//   }
//
//   void _initializeAnimations() {
//     final size = MediaQuery.of(context).size;
//     final startLeft = size.width / 2 - 15;
//     final startTop = size.height / 2 - 40;
//
//     _leftAnimation = Tween<double>(begin: startLeft, end: 20.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//     _topAnimation = Tween<double>(begin: startTop, end: 60.0).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );
//
//     setState(() => _animationsInitialized = true);
//
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted) _controller.forward();
//     });
//
//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed && !_hasNavigated) {
//         _hasNavigated = true;
//         Get.offNamed('/homeMain');
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final addressProvider = Provider.of<AddressProvider>(context, listen: false);
//     final lat = addressProvider.position?.latitude ?? 0.0;
//     final lon = addressProvider.position?.longitude ?? 0.0;
//
//     final initialCameraPosition = CameraPosition(
//       target: LatLng(lat, lon),
//       zoom: 17.0,
//     );
//
//     return Scaffold(
//       backgroundColor: Colors.green.shade50,
//       body: Stack(
//         children: [
//           GoogleMap(
//             initialCameraPosition: initialCameraPosition,
//             onMapCreated: (controller) => _mapController = controller,
//             zoomControlsEnabled: false,
//             myLocationButtonEnabled: false,
//           ),
//
//           if (_animationsInitialized)
//             AnimatedBuilder(
//               animation: _controller,
//               builder: (context, child) {
//                 return Positioned(
//                   left: _leftAnimation.value,
//                   top: _topAnimation.value,
//                   child: const Hero(
//                     tag: 'locationIcon',
//                     child: Icon(Iconsax.location5, color: Colors.grey, size: 30),
//                   ),
//                 );
//               },
//             ),
//
//           /// Address Text
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.only(top: 300),
//               child: Consumer<AddressProvider>(
//                 builder: (context, provider, _) {
//                   final placemark = provider.placemark;
//                   if (placemark == null) {
//                     return const Text(
//                       "Loading your address...",
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                       textAlign: TextAlign.center,
//                     );
//                   }
//
//                   final parts = [
//                     placemark.subLocality,
//                     placemark.locality,
//                     placemark.administrativeArea,
//                     placemark.postalCode
//                   ].where((e) => e != null && e!.isNotEmpty).map((e) => e!).toList();
//
//                   final firstLine = parts.isNotEmpty ? parts.first : "";
//                   final secondLine = parts.length > 1 ? parts.sublist(1).join(', ') : "";
//
//                   return RichText(
//                     textAlign: TextAlign.center,
//                     text: TextSpan(
//                       children: [
//                         TextSpan(
//                           text: firstLine,
//                           style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const TextSpan(text: "\n", style: TextStyle(fontSize: 4)),
//                         TextSpan(
//                           text: secondLine,
//                           style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.w800,
//                             color: Colors.black87,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
