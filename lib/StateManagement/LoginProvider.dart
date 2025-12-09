import 'dart:async';
import 'dart:convert';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../CustomWidget/ProgressBarCustom.dart';
import '../RenderWidget/CustomRender.dart';
import '../Screens/Crediential/Otp.dart';
import '../SrankBazaar.dart';

class LoginState with ChangeNotifier {
  final progress = Progressbar();

  // Controllers
  final numberController = TextEditingController();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final referController = TextEditingController();

  // Form keys - unique for login & signup
  final loginFormKey = GlobalKey<FormState>();
  final signupFormKey = GlobalKey<FormState>();

  // Error handling
  String? errorMessage;
  String? textFieldMessage;

  // Page view properties
  int _currentIndex = 0;
  late final PageController _pageController;
  Timer? _timer;
  bool _isAutoScrollStarted = false;

  // Login type toggle
  String _text = 'loginWithEmail';
  bool _fieldShow = true;

  // Getters
  int get currentIndex => _currentIndex;
  PageController get pageController => _pageController;
  String get text => _text.tr;
  bool get fieldShow => _fieldShow;
  bool get isAutoScrollStarted => _isAutoScrollStarted;

  LoginState() {
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    numberController.dispose();
    emailController.dispose();
    nameController.dispose();
    referController.dispose();
    super.dispose();
  }

  void updateIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void startAutoScroll(List listOfItems) {
    if (_isAutoScrollStarted) return;
    _isAutoScrollStarted = true;

    Future.delayed(const Duration(seconds: 1), () {
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (_currentIndex < listOfItems.length - 1) {
          _currentIndex++;
          if (_pageController.hasClients) {
            _pageController.animateToPage(
              _currentIndex,
              duration: const Duration(milliseconds: 500),
              curve: Curves.ease,
            );
          }
          notifyListeners();
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  // Validate login form
  bool validateLoginForm() {
    if (loginFormKey.currentState?.validate() ?? false) {
      return true;
    } else {
      errorMessage = 'fieldNotEmpty'.tr;
      notifyListeners();
      return false;
    }
  }

  // Validate signup form
  bool validateSignupForm() {
    if (signupFormKey.currentState?.validate() ?? false) {
      return true;
    } else {
      errorMessage = 'fieldNotEmpty'.tr;
      notifyListeners();
      return false;
    }
  }

  // Toggle login type (email/phone)
  void toggleText() {
    if (_text == 'loginWithEmail') {
      _text = 'loginWithPhone';
      _fieldShow = false;
    } else {
      _text = 'loginWithEmail';
      _fieldShow = true;
    }
    notifyListeners();
  }

  // Login with OTP
  Future<void> loginWithOtp(BuildContext context, String number, bool navigate) async {
    progress.show();

    try {
      final response = await SrankBazaar.loginNum(number);
      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body.toString());
        if (data['status'] == true) {
          showCustomSnackBar("Wow ", 'Four digit OTP sent to your number');
          debugPrint("LoginOtp${data['OTP']}");

          try {
            await SrankBazaar.numberOtp(number, data['OTP'].toString());
            if (navigate && context.mounted) {
              progress.hide();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => OtpVerify(
                    callFuncton: '/verifyLogin',
                    data: {"number": number},
                  ),
                ),
              );
            }
          } catch (e) {
            debugPrint('Error: $e');
            progress.hide();
          }
        } else {
          progress.hide();
          Get.offNamed('/registration');
        }
      } else {
        progress.hide();
      }
    } catch (e) {
      debugPrint('Error in loginWithOtp: $e');
      progress.hide();
    }
  }

  // Facebook events
  final facebookAppEvents = FacebookAppEvents();

  // Signup with OTP
  Future<void> signupWithOtp(
      BuildContext context,
      String name,
      String email,
      String number,
      String refer,
      bool navigate,
      ) async {
    progress.show();

    try {
      final response = await SrankBazaar.registerUser(name, email, number);
      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body.toString());
        if (data['status'] == true) {
          showCustomSnackBar("Wow ", 'Four digit OTP sent to your number');

          // Facebook event logging
          facebookAppEvents.logCompletedRegistration(registrationMethod: "phone_otp");
          facebookAppEvents.logEvent(
            name: "fb_mobile_complete_registration",
            parameters: {
              'name': name,
              'email': email,
              'number': number,
            },
          ).then((_) {
            debugPrint("✅ Facebook CompletedRegistration event sent.");
          });

          try {
            await SrankBazaar.numberOtp(number, data['OTP'].toString());
            if (context.mounted) {
              progress.hide();
              final otpPage = OtpVerify(
                callFuncton: '/verifySignup',
                data: {
                  "name": name,
                  "email": email,
                  "number": number,
                  "refer": refer,
                  "OTP": data['OTP'].toString()
                },
              );
              if (navigate) {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => otpPage));
              } else {
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => otpPage));
              }
            }
          } catch (e) {
            debugPrint('Error: $e');
            progress.hide();
          }
        } else {
          progress.hide();
          Get.offNamed('/login');
        }
      } else {
        progress.hide();
      }
    } catch (e) {
      debugPrint('Error in signupWithOtp: $e');
      progress.hide();
    }
  }
}
