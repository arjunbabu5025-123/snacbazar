import 'dart:async';
import 'dart:io';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:srankbazaar/service/app_permission_service.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:latlong2/latlong.dart' as fm; // 👈 flutter_map LatLng alias
import 'package:apple_maps_flutter/apple_maps_flutter.dart' as am;

class SelectLocationMap extends StatefulWidget {
  final String? initialLat;
  final String? initialLng;
  final Function(dynamic)? onLocationSelected;

  const SelectLocationMap({
    super.key,
    this.initialLat,
    this.initialLng,
    this.onLocationSelected,
  });

  @override
  _SelectLocationMapState createState() => _SelectLocationMapState();
}

class _SelectLocationMapState extends State<SelectLocationMap> {
  am.AppleMapController? _appleMapController;
  final MapController _flutterMapController = MapController();

  // ✅ Two different LatLng objects for both platforms
  late am.LatLng _applePosition;
  late fm.LatLng _flutterPosition;

  String _currentAddress = "Fetching location...";

  @override
  void initState() {
    super.initState();
    final lat = double.tryParse(widget.initialLat ?? '') ?? 0.0;
    final lng = double.tryParse(widget.initialLng ?? '') ?? 0.0;
    _applePosition = am.LatLng(lat, lng);
    _flutterPosition = fm.LatLng(lat, lng);
    _onMapTapped(lat, lng);
  }

  /// ✅ Reverse geocode
  Future<void> _onMapTapped(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      String formattedAddress = '';
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        formattedAddress = [
          place.name,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode,
          place.country,
        ].where((e) => e != null && e.isNotEmpty).join(', ');
      }

      setState(() {
        _applePosition = am.LatLng(latitude, longitude);
        _flutterPosition = fm.LatLng(latitude, longitude);
        _currentAddress =
            formattedAddress.isNotEmpty ? formattedAddress : 'Unknown location';
      });

      // ✅ send back proper LatLng object
      widget.onLocationSelected?.call(am.LatLng(latitude, longitude));
    } catch (e) {
      debugPrint('Error fetching address: $e');
    }
  }

  /// ✅ Move to current location
  Future<void> _goToCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await AppPermissionService.instance.ensureLocationPermission(
          requestIfDenied: true,
        );
        permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final lat = position.latitude;
      final lng = position.longitude;

      if (Platform.isIOS) {
        _appleMapController?.moveCamera(
          am.CameraUpdate.newCameraPosition(
            am.CameraPosition(target: am.LatLng(lat, lng), zoom: 16),
          ),
        );
      } else {
        _flutterMapController.move(fm.LatLng(lat, lng), 16);
      }

      _onMapTapped(lat, lng);
    } catch (e) {
      debugPrint('Error getting current location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        /// ✅ Fullscreen Map
        Positioned.fill(
          child: Platform.isIOS
              ? am.AppleMap(
                  onMapCreated: (controller) =>
                      _appleMapController = controller,
                  mapType: am.MapType.standard,
                  initialCameraPosition: am.CameraPosition(
                    target: _applePosition,
                    zoom: 16,
                  ),
                  annotations: {
                    am.Annotation(
                      annotationId: am.AnnotationId('selected_marker'),
                      position: _applePosition,
                      draggable: true,
                      onDragEnd: (pos) =>
                          _onMapTapped(pos.latitude, pos.longitude),
                      icon: am.BitmapDescriptor.markerAnnotationWithHue(
                          am.BitmapDescriptor.hueBlue),
                    ),
                  },
                  onTap: (pos) => _onMapTapped(pos.latitude, pos.longitude),
                )
              : FlutterMap(
                  mapController: _flutterMapController,
                  options: MapOptions(
                    initialCenter: _flutterPosition,
                    initialZoom: 16,
                    onTap: (tapPosition, point) =>
                        _onMapTapped(point.latitude, point.longitude),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _flutterPosition,
                          width: 50,
                          height: 50,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),

        /// ✅ Address bar on top
        Positioned(
          top: 50,
          left: 16,
          right: 16,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _currentAddress,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          right: 20,
          child: FloatingActionButton(
            backgroundColor: CustomColor.hometopBars,
            onPressed: _goToCurrentLocation,
            child: const Icon(Icons.my_location, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
