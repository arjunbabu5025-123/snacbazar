
import 'dart:async';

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
import 'package:srankbazaar/service/app_permission_service.dart';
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
  bool _hasNavigated = false;
  bool _isFastRecovery = false;

  @override
  void initState() {
    super.initState();

    try {
      final facebookAppEvents = FacebookAppEvents();
      facebookAppEvents.logEvent(
        name: "app_open",
        parameters: {'platform': 'flutter'},
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint("FacebookAppEvents logEvent error: $e");
      }
    }

    _bootstrapAndNavigate();
  }

  void _navigateOnce(String routeName, {dynamic arguments}) {
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;
    Get.offAllNamed(routeName, arguments: arguments);
  }

  Future<void> _bootstrapAndNavigate() async {
    await _navigateNext();
    if (!_isFastRecovery && mounted) {
      unawaited(_initData());
    }
  }

  Future<void> _initData() async {
    try {
      await DBHelper.getInstance.showAllTables();
      if (!mounted) return;
      unawaited(
        Provider.of<StateProvider>(context, listen: false)
            .loadStatesFromAsset(),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Splash local init error: $e");
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _isFastRecovery) return;
      try {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final addressProvider =
            Provider.of<AddressProvider>(context, listen: false);
        final recomended =
            Provider.of<RecomendedServices>(context, listen: false);
        final updateProvider =
            Provider.of<UpdateProvider>(context, listen: false);
        await Future.wait<void>([
          // Only check existing permission at startup; never trigger a
          // concurrent Geolocator.requestPermission() dialog during Splash.
          addressProvider.updateLocationData(
            context,
            requestPermissionIfDenied: false,
          ),
          userProvider.fetchBanners(),
          userProvider.fetchCategory(),
          userProvider.fetchProfessionalSkills(),
          recomended.RecomenededUpdate(),
          updateProvider.checkForUpdate(playStore, AppStoreLink),
        ]);
      } catch (e) {
        if (kDebugMode) {
          print("Error fetching initial data: $e");
        }
      }
    });
  }

  Future<bool> _hasPendingRecoveryTask() async {
    try {
      await UserRepository.reloadPrefs();
      if ((UserRepository.getPendingRazorpayNativeReply() ?? '').isNotEmpty) {
        return true;
      }
      if ((UserRepository.getPendingBusinessSuccessOrder() ?? '').isNotEmpty) {
        return true;
      }
      if ((UserRepository.getPendingMediaContextJson() ?? '').isNotEmpty) {
        return true;
      }
      final pending = await DBHelper.getInstance.getActivePendingPayments();
      return pending.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _navigateNext() async {
    try {
      final splashScreenState =
          Provider.of<SplashScreenState>(context, listen: false);
      final isLoggedInAlready = splashScreenState.checkLoginStatus();
      final fastRecovery = isLoggedInAlready && await _hasPendingRecoveryTask();
      _isFastRecovery = fastRecovery;

      if (fastRecovery) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigateOnce(Routes.home);
        });
        return;
      }

      unawaited(_initData());
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted || _hasNavigated) return;

      final addressProvider =
          Provider.of<AddressProvider>(context, listen: false);

      // Run sequential, timeout-guarded startup permissions without letting
      // any denied/cancelled/timed-out callback block navigation.
      await splashScreenState.requestPermissionsSafely();
      if (!mounted || _hasNavigated) return;

      // If location permission is granted and not already resolved on splash frame 1,
      // refresh location in the background without blocking navigation.
      if (addressProvider.placemark == null &&
          await AppPermissionService.instance.isLocationGranted() &&
          mounted) {
        unawaited(
          addressProvider.updateLocationData(
            context,
            requestPermissionIfDenied: false,
          ),
        );
      }

      if (!mounted || _hasNavigated) return;

      final isLoggedIn = splashScreenState.checkLoginStatus();
      if (isLoggedIn) {
        _navigateOnce(Routes.home);
        return;
      }

      Uri? initialUri;
      try {
        final appLinks = AppLinks();
        initialUri = await appLinks
            .getInitialLink()
            .timeout(const Duration(seconds: 3), onTimeout: () => null);
      } catch (e) {
        if (kDebugMode) {
          debugPrint("AppLinks initial link error: $e");
        }
      }

      if (!mounted || _hasNavigated) return;

      if (initialUri != null && initialUri.path == Routes.registration) {
        final referCode = initialUri.queryParameters['refer_code'];
        _navigateOnce(
          Routes.registration,
          arguments: (referCode != null && referCode.isNotEmpty)
              ? {'refer_code': referCode}
              : null,
        );
      } else {
        _navigateOnce(Routes.login);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Splash navigation error: $e");
      }
      if (mounted && !_hasNavigated) {
        final isLoggedIn = Provider.of<SplashScreenState>(context, listen: false)
            .checkLoginStatus();
        _navigateOnce(isLoggedIn ? Routes.home : Routes.login);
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
        decoration: BoxDecoration(
          image: DecorationImage(
            image: ResizeImage(
              const AssetImage(
                  "assets/images/logo/WhatsApp Image 2025-07-12 at 4.00.27 PM.jpeg"),
              width: 720,
            ),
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
