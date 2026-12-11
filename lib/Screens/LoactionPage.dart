import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import '../StateManagement/AdressProvider.dart';

class CurrentLocationScreen extends StatelessWidget {
  const CurrentLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Provider.of<AddressProvider>(context);
    final placemark = home.placemark;
    final locationParts = placemark == null
        ? <String>[]
        : [
            placemark.name,
            placemark.subLocality,
            placemark.locality,
            placemark.administrativeArea,
            placemark.country,
            placemark.postalCode,
          ]
            .where((e) => e != null && e.trim().isNotEmpty)
            .map((e) => e!.trim())
            .toList();
    final locationText =
        locationParts.isNotEmpty ? locationParts.join(', ') : "please_wait".tr;

    return Scaffold(
      backgroundColor: const Color(0xFFDFF7FF),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text('current_location'.tr),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.green,
                    width: 2,
                  ),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: Colors.green, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tooltip(
                        message: locationText, // Full text on long press
                        child: Text(
                          locationText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            onPressed: home.isLoading
                ? null
                : () {
                    home.updateLocationData(
                      context,
                      requestPermissionIfDenied: true,
                      forceRefresh: true,
                    );
                  },
            backgroundColor: Colors.green,
            child: home.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'get_current_location'.tr,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
