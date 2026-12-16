import 'dart:convert';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/UserRepository.dart';
import '../../Config/Validation.dart';
import '../../Constant/ConstantString.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../StateManagement/AdressProvider.dart';
import '../../StateManagement/LoginProvider.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../../StateManagement/TimerProvider.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';
import 'SignupProvider.dart';

class OtpVerify extends StatefulWidget {
  final Map<String, dynamic> data;
  final String callFuncton;
  const OtpVerify({
    super.key,
    required this.callFuncton,
    required this.data,
  });

  @override
  State<OtpVerify> createState() => _OtpVerifyState();
}

class _OtpVerifyState extends State<OtpVerify> {
  final progress = Progressbar();

  FocusNode focusNode = FocusNode();
  late TextEditingController pinController;
  Widget animation(int index, int delay, Widget child) {
    return index == 1
        ? FadeInDown(
            delay: Duration(milliseconds: delay),
            child: child,
          )
        : FadeInUp(
            delay: Duration(milliseconds: delay),
            child: child,
          );
  }

  @override
  void initState() {
    pinController = TextEditingController();
    super.initState();
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    timerProvider.resendOTP();
    progress.hide();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(0, 60, 0, 0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Consumer<LoginState>(
                builder: (context, loginState, child) {
                  if (loginState.currentIndex == 0) {
                    loginState.startAutoScroll(listOfItems);
                  }
                  return Column(
                    children: [
                      // PageView for images/text
                      SizedBox(
                        height: size.height * 0.49,
                        child: PageView.builder(
                          controller: loginState.pageController,
                          itemCount: listOfItems.length,
                          onPageChanged: (newIndex) {
                            loginState.updateIndex(newIndex);
                          },
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                // Image Animation
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  width: size.width,
                                  height: size.height / 4,
                                  child: animation(
                                    index,
                                    100,
                                    Image.asset(listOfItems[index].img),
                                  ),
                                ),
                                animation(
                                  index,
                                  200,
                                  Text(
                                    listOfItems[index].title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                animation(
                                  index,
                                  500,
                                  Text(
                                    listOfItems[index].subTitle,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),

              // OTP Input Form
              Form(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Pinput(
                          autofocus: false,
                          controller: pinController,
                          focusNode: focusNode,
                          onCompleted: (pin) {
                            progress.show();
                            if (widget.callFuncton == "/verifyLogin") {
                              _verifyLogin(context, pin);
                            } else if (widget.callFuncton == "/verifySignup") {
                              _verifySignup(context, pin);
                            }
                          },
                          validator: (value) {
                            pinController = TextEditingController();
                            if (value == null || value.isEmpty) {
                              pinController = TextEditingController();
                              return 'Please enter the OTP';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('${"otpSentYourMob".tr} ${widget.data['number']}'),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!(Provider.of<TimerProvider>(context)
                                  .remainingTime <=
                              0))
                            Text(
                              'sendOTPAgainIn'.tr,
                              style: TextStyle(fontSize: 14),
                            ),
                          if (!(Provider.of<TimerProvider>(context)
                                  .remainingTime <=
                              0))
                            Text(
                              ' 00:${Provider.of<TimerProvider>(context).remainingTime} ${"second".tr}',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors
                                      .blue), // Make the remaining time blue
                            ),
                          SizedBox(height: 20),
                          if (Provider.of<TimerProvider>(context)
                                  .remainingTime <=
                              0)
                            TextButton(
                              onPressed: () {
                                final timerProvider =
                                    Provider.of<TimerProvider>(context,
                                        listen: false);
                                timerProvider.resendOTP();
                                if (widget.callFuncton == "/verifyLogin") {
                                  Provider.of<SignInProvider>(context,
                                          listen: false)
                                      .loginWithOtp(context,
                                          widget.data['number'], false);
                                } else if (widget.callFuncton ==
                                    "/verifySignup") {
                                  Provider.of<Signupprovider>(context,
                                          listen: false)
                                      .signupWithOtp(
                                          context,
                                          widget.data['name'],
                                          widget.data['email'],
                                          widget.data['number'],
                                          widget.data['refer'],
                                          false);
                                }
                              },
                              child: Text('resentOTP'.tr),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Consent Text
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                child: Column(
                  children: [
                    Text(
                      OtpCondition,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                      softWrap: true,
                      maxLines: 4,
                      overflow: TextOverflow.fade,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _verifyLogin(BuildContext context, String pin) {
    SrankBazaar.verifyOTP(widget.data['number'], pin).then((response) async {
      if (response == null) {
        progress.hide();
        Get.snackbar("Error", "No response from server");
        return;
      }

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == true) {
          String token = data['user']['user_id'].toString();
          final accessToken = data['access_token']?.toString() ?? '';
          await UserRepository.setSUID(token);
          if (accessToken.isNotEmpty) {
            AuthStore.token = accessToken;
            await UserRepository.setToken(accessToken);
          }
          progress.hide();
          Get.offAllNamed('/home');
          if (context.mounted) {
            context.read<UserProvider>().initFCMToken();
          }
        } else {
          progress.hide();
          showCustomSnackBar(
            'Invalid OTP!',
            'The OTP you entered is incorrect.',
            color: Colors.red.shade700,
          );
        }
      } else {
        progress.hide();
        Get.snackbar("Error", "Something went wrong. Try again later");
      }
    }).catchError((error) {
      progress.hide();
      Get.snackbar("Error", error.toString());
    });
  }

  void _verifySignup(BuildContext context, String pin) {
    if (pin.isEmpty) {
      showCustomSnackBar(
        'Ohh No!',
        'Please enter the OTP',
        color: Colors.red.shade700,
      );
      return;
    }

// Always call verify OTP
    SrankBazaar.verifyOtpRegister(
      mobile: widget.data['number'],
      otp: pin, // use entered OTP
    ).then((response) async {
      if (response == null) {
        return;
      }
      if (!context.mounted) return;
      final home = Provider.of<AddressProvider>(context, listen: false).placemark;
      try {
        final data = jsonDecode(response.body);
        final address = await getDeviceInfoString();
        if (data["status"] == true || data["status"] == "200") {
          SrankBazaar.completeRegistration(
                  name: widget.data['name'],
                  mobile: widget.data['number'],
                  email: widget.data['email'],
                  signupAddress:
                      '${home?.name ?? ''}, ${home?.subLocality ?? ''}, ${home?.locality ?? ''}, ${home?.administrativeArea ?? ''}, ${home?.country ?? ''}, ${home?.postalCode ?? ''}',
                  deviceId: address,
                  referCode: widget.data['refer'])
              .then((response) async {
            if (response == null) {
              return;
            }
            var data = jsonDecode(response.body);
            if (data['status'] == true) {
              progress.hide();
              final accessToken = data['access_token']?.toString() ?? '';
              await UserRepository.setSUID(data['user']['user_id'].toString());
              if (accessToken.isNotEmpty) {
                AuthStore.token = accessToken;
                await UserRepository.setToken(accessToken);
              }
              Get.offAllNamed('/home');
              if (context.mounted) {
                context.read<UserProvider>().initFCMToken();
              }
            } else {
              progress.hide();
              Navigator.pushReplacementNamed(context, '/login');
            }
          });
        } else {
          progress.hide();
          showCustomSnackBar(
            'Invalid OTP!',
            'The OTP you entered is incorrect.',
            color: Colors.red.shade700,
          );
        }
      } catch (e) {
        progress.hide();
        print("❌ JSON error: $e");
      }
    });


    return;


    final home = Provider.of<AddressProvider>(context, listen: false).placemark;
    try {
      if (widget.data['OTP'] != null) {
        int otp = int.parse(widget.data['OTP']);
        if (otp == int.parse(pin)) {
          SrankBazaar.verifyOTPRegisterUser(
                  widget.data['name'],
                  widget.data['email'],
                  widget.data['number'],
                  '${home!.name}, ${home.subLocality}, ${home.locality}, ${home.administrativeArea}, ${home.country}, ${home.postalCode}',
                  widget.data['refer'])
              .then((response) async {
            if (response?.statusCode == 200) {
              var responseData = await response!.stream.bytesToString();
              var data = jsonDecode(responseData);
              if (data['status'] == true) {
                progress.hide();
                UserRepository.setSUID(data['token']);
                Get.offAllNamed('/home');
                context.read<UserProvider>().initFCMToken();
              } else {
                progress.hide();
                Navigator.pushReplacementNamed(context, '/login');
              }
            }
          });
        } else {
          progress.hide();
          showCustomSnackBar(
            'Invalid OTP!',
            'The OTP you entered is incorrect.',
            color: Colors.red.shade700,
          );
        }
      } else {
        progress.hide();
        showCustomSnackBar(
          'Invalid OTP!',
          'The OTP you entered is incorrect.',
          color: Colors.red.shade700,
        );
      }
    } catch (e) {
      progress.hide();
      showCustomSnackBar(
        'Error!',
        'Something went wrong. Please try again.',
        color: Colors.red.shade700,
      );
    } finally {
      progress.hide();
    }
  }
}
