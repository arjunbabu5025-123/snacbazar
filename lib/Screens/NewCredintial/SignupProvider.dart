// ✅ Provider Class (BusinessFormProvider.dart)
import 'dart:convert';

import 'package:facebook_app_events/facebook_app_events.dart';

import '../../Comptech.dart';
import '../../RenderWidget/CustomRender.dart';
import 'Otp.dart';
import 'dart:async';

class Signupprovider with ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController referController = TextEditingController();

  void referAddLink() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = Get.arguments as Map<String, dynamic>?;
      if (args != null && args['refer_code'] != null) {
        referController.text = args['refer_code'];
      }
    });
  }

  Map<String, String?> fieldErrors = {
    'name': null,
    'phone': null,
    'email': null,
  };

  bool _submitted = false;

  // Validate a field and notify
  void validateSingleField(String field) {
    String formatted = formatPhoneNumber(phoneController.text);
    phoneController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    phoneController.text = formatted;
    _validateSingleFieldWithoutNotify(field);
    notifyListeners();
  }

  void _validateSingleFieldWithoutNotify(String field) {
    switch (field) {
      case 'name':
        fieldErrors['name'] =
            nameController.text.trim().isEmpty ? 'Name is required' : null;
        break;
      case 'phone':
        if (phoneController.text.trim().isEmpty) {
          fieldErrors['phone'] = 'Phone number is required';
        } else if (phoneController.text.length != 10) {
          fieldErrors['phone'] = 'Enter a valid 10-digit phone';
        } else {
          fieldErrors['phone'] = null;
        }
        break;
      case 'email':
        if (emailController.text.trim().isNotEmpty) {
          if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$')
              .hasMatch(emailController.text.trim())) {
            fieldErrors['email'] = 'Enter a valid email';
          } else {
            fieldErrors['email'] = null;
          }
        } else {
          fieldErrors['email'] = null;
        }

        break;
    }
  }

  bool validateFieldsWithoutNotify() {
    _validateSingleFieldWithoutNotify('name');
    _validateSingleFieldWithoutNotify('phone');
    _validateSingleFieldWithoutNotify('email');
    return fieldErrors.values.every((error) => error == null);
  }

  bool get shouldShowErrors => _submitted;
  bool get isFormValidForButton {
    _validateSingleFieldWithoutNotify('name');
    _validateSingleFieldWithoutNotify('phone');
    _validateSingleFieldWithoutNotify('email');
    return fieldErrors.values.every((error) => error == null);
  }

  bool validateFields() {
    _submitted = true;
    _validateSingleFieldWithoutNotify('name');
    _validateSingleFieldWithoutNotify('phone');
    _validateSingleFieldWithoutNotify('email');
    notifyListeners();
    return fieldErrors.values.every((error) => error == null);
  }

  void clearFields() {
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    referController.clear();
    fieldErrors.updateAll((key, value) => null);
    _submitted = false;
    notifyListeners();
  }

  final progress = Progressbar();
  final facebookAppEvents = FacebookAppEvents();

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
          facebookAppEvents.logCompletedRegistration(
              registrationMethod: "phone_otp");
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
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => otpPage));
              } else {
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => otpPage));
              }
              progress.hide();
            }
          } catch (e) {
            debugPrint('Error: $e');
            progress.hide();
          }
        } else {
          progress.hide();
          Get.offNamed('/login');
          Get.snackbar("Wow!", data['message']);
        }
      } else {
        progress.hide();
      }
    } catch (e) {
      debugPrint('Error in signupWithOtp: $e');
      progress.hide();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    referController.dispose();
    super.dispose();
  }
}

class SignInProvider extends ChangeNotifier {
  final TextEditingController emailPhoneController = TextEditingController();
  String emailPhone = '';
  bool isValid = false;
  String? errorMessage;
  bool isEmail = false;
  bool isPhone = false;

  void errorEmailPhone() {
    if (emailPhone.isEmpty) {
      errorMessage = 'Email or Phone is required';
    } else if (!isEmail && !isPhone) {
      errorMessage = 'Enter a valid email or 10-digit phone number';
    } else {
      errorMessage = null;
    }
    notifyListeners();
  }

  void updateEmailPhone(String value) {
    if (value.isEmpty) {
      errorMessage = 'Email or Phone is required';
      emailPhone = '';
    } else {
      errorMessage = null;

      if (isPhoneNumber(value)) {
        // Phone number sanitize करें
        String formatted = formatPhoneNumber(value);

        // Controller में formatted value set करें
        emailPhoneController.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
        emailPhone = formatted;
      } else {
        emailPhone = value.trim();
      }
    }

    validate();
    notifyListeners();
  }

  bool isPhoneNumber(String input) {
    final phoneReg = RegExp(r'^[+\d\s()-]+$');
    return phoneReg.hasMatch(input);
  }

  void validate() {
    isEmail = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailPhone);
    isPhone = RegExp(r'^\d{10}$').hasMatch(emailPhone);
    isValid = isEmail || isPhone;
  }

  final progress = Progressbar();

  Future<void> loginWithOtp(
      BuildContext context, String number, bool navigate) async {
    progress.show();
    try {
      final response = await SrankBazaar.loginNum(number);
      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(response.body.toString());
        if (data['status'] == true) {
          showCustomSnackBar("Wow ", 'Four digit OTP sent to your number');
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
          Get.offNamed(Routes.registration, arguments: {
            '/data': number,
            '/isEmail': isEmail,
            '/isPhone': isPhone,
          });
        }
      } else {
        progress.hide();
        Get.offNamed(Routes.registration, arguments: {
          '/data': number,
          '/isEmail': isEmail,
          '/isPhone': isPhone,
        });
      }
    } catch (e) {
      debugPrint('Error in loginWithOtp: $e');
      progress.hide();
    }
  }

  @override
  void dispose() {
    emailPhoneController.dispose();
    super.dispose();
  }
}
