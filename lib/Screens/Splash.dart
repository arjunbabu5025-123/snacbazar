import 'dart:convert';

import 'package:api_caller/api_caller.dart';
import 'package:app_links/app_links.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:srankbazaar/Constant/ConstantString.dart';
import 'package:srankbazaar/bittudev.dart';
import '../Database/DBHelper.dart';
import '../Route/RoutesNames.dart';
import '../SrankBazaar.dart';
import '../StateManagement/StateProvider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    final facebookAppEvents = FacebookAppEvents();
    facebookAppEvents.logEvent(
      name: "app_open",
      parameters: {'platform': 'flutter'},
    );
    _initData();
    _navigateNext(); // ✅ Navigation यहां से होगा
  }

  Future<void> _initData() async {
    await DBHelper.getInstance.showAllTables();
    Provider.of<StateProvider>(context, listen: false).loadStatesFromAsset();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final addressProvider =
            Provider.of<AddressProvider>(context, listen: false);
        final recomended =
            Provider.of<RecomendedServices>(context, listen: false);
        final updateProvider =
            Provider.of<UpdateProvider>(context, listen: false);
        await Future.wait<void>([
          addressProvider.updateLocationData(context),
          userProvider.fetchBanners(),
          userProvider.fetchCategory(),
          userProvider.fetchProfessionalSkills(),
          recomended.RecomenededUpdate(),
          // userProvider.fetchDataVideo(),
          updateProvider.checkForUpdate(playStore, AppStoreLink),
        ]);
      } catch (e) {
        if (kDebugMode) {
          print("Error fetching initial data: $e");
        }
      }
    });
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    final splashScreenState =
        Provider.of<SplashScreenState>(context, listen: false);

    if (await splashScreenState.checkLoginStatus()) {
      try {
        final response = await ApiHelperBase.get(server);

        if (response != null && response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          final savedByMe = decoded['server'] ?? true;

          if (savedByMe == true) {
            Get.offAllNamed(Routes.home);
          } else {
            Get.offAllNamed(Routes.serverMaintenance);
          }
        } else {
          Get.offAllNamed(Routes.home);
        }
      } catch (e) {
        // Agar exception aaye
        print("Server check failed: $e");
        Get.offAllNamed(Routes.home);
      }
    } else {
      final appLinks = AppLinks();
      final initialUri = await appLinks.getInitialLink();
      if (initialUri != null && initialUri.path == Routes.registration) {
        return;
      } else {
        Get.offAllNamed(Routes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
                "assets/images/logo/WhatsApp Image 2025-07-12 at 4.00.27 PM.jpeg"),
            fit: BoxFit.fill,
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.only(top: 450),
          child: SpinKitWaveSpinner(
            color: Colors.green,
            size: 60.0,
          ),
        ),
      ),
    );
  }
}
