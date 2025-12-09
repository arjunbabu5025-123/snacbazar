// // FIXED LOGIN WIDGET
// import 'dart:io';
//
// import 'package:animate_do/animate_do.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:provider/provider.dart';
// import 'package:smooth_page_indicator/smooth_page_indicator.dart';
// import '../../Constant/ConstantString.dart';
// import '../../CustomWidget/SrankButton.dart';
// import '../../CustomWidget/SrankTextButton.dart';
// import '../../RenderWidget/TermsCondition.dart';
// import '../../StateManagement/HomeManagement.dart';
// import '../../StateManagement/LoginProvider.dart';
//
// class Login extends StatelessWidget {
//   const Login({Key? key}) : super(key: key);
//
//   Widget animation(int index, int delay, Widget child) {
//     if (index == 1) {
//       return FadeInDown(
//         delay: Duration(milliseconds: delay),
//         child: child,
//       );
//     }
//     return FadeInUp(
//       delay: Duration(milliseconds: delay),
//       child: child,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     var size = MediaQuery.of(context).size;
//     return Scaffold(
//       body: SafeArea(
//         child: Consumer<LoginState>(
//           builder: (context, loginState, child) {
//             // Start auto scroll only once
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               if (loginState.currentIndex == 0 && !loginState.isAutoScrollStarted) {
//                 loginState.startAutoScroll(listOfItems);
//               }
//             });
//
//             return SingleChildScrollView(
//               child: Column(
//                 children: [
//                   SizedBox(
//                     height: size.height * 0.5,
//                     child: PageView.builder(
//                       controller: loginState.pageController,
//                       itemCount: listOfItems.length,
//                       onPageChanged: (newIndex) {
//                         loginState.updateIndex(newIndex);
//                       },
//                       physics: const BouncingScrollPhysics(),
//                       itemBuilder: ((context, index) {
//                         return Container(
//                           width: size.width,
//                           child: Column(
//                             children: [
//                               Container(
//                                 margin: const EdgeInsets.fromLTRB(5, 0, 5, 5),
//                                 width: size.width,
//                                 height: size.height / 4,
//                                 child: animation(
//                                   index,
//                                   100,
//                                   Image.asset(
//                                     listOfItems[index].img,
//                                     fit: BoxFit.contain,
//                                   ),
//                                 ),
//                               ),
//                               animation(
//                                 index,
//                                 200,
//                                 Text(
//                                   listOfItems[index].title,
//                                   textAlign: TextAlign.center,
//                                   style: const TextStyle(
//                                     fontSize: 20,
//                                     color: Colors.blue,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                               animation(
//                                 index,
//                                 500,
//                                 Text(
//                                   listOfItems[index].subTitle,
//                                   textAlign: TextAlign.center,
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       }),
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         /// PAGE INDICATOR
//                         SmoothPageIndicator(
//                           controller: loginState.pageController,
//                           count: listOfItems.length,
//                           effect: const ExpandingDotsEffect(
//                             spacing: 6.0,
//                             radius: 10.0,
//                             dotWidth: 10.0,
//                             dotHeight: 5.0,
//                             expansionFactor: 3.8,
//                             dotColor: Colors.grey,
//                             activeDotColor: Colors.green,
//                           ),
//                           onDotClicked: (newIndex) {
//                             loginState.updateIndex(newIndex);
//                             loginState.pageController.animateToPage(
//                               newIndex,
//                               duration: const Duration(milliseconds: 500),
//                               curve: Curves.ease,
//                             );
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   Form(
//                     key: loginState.loginFormKey, // Use login form key
//                     child: Column(
//                       children: <Widget>[
//                         Padding(
//                           padding: const EdgeInsets.all(18.0),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 'login'.tr,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 20,
//                                 ),
//                               ),
//                               DropdownButton<String>(
//                                 value: Get.locale?.languageCode,
//                                 elevation: 16,
//                                 style: const TextStyle(color: Colors.black),
//                                 underline: Container(
//                                   height: 2,
//                                   color: Colors.green,
//                                 ),
//                                 onChanged: (String? newValue) {
//                                   if (newValue != null) {
//                                     Locale newLocale;
//                                     switch (newValue) {
//                                       case 'en':
//                                         newLocale = const Locale('en', 'US');
//                                         break;
//                                       case 'hi':
//                                         newLocale = const Locale('hi');
//                                         break;
//                                       case 'ar':
//                                         newLocale = const Locale('ar');
//                                         break;
//                                       default:
//                                         newLocale = const Locale('en', 'US');
//                                         break;
//                                     }
//                                     // Check if LanguageProvider exists before using it
//                                     try {
//                                       Provider.of<LanguageProvider>(context, listen: false)
//                                           .changeLanguage(newLocale);
//                                     } catch (e) {
//                                       print('LanguageProvider not found: $e');
//                                     }
//                                     Get.updateLocale(newLocale);
//                                   }
//                                 },
//                                 items: <String>['en', 'hi', 'ar']
//                                     .map<DropdownMenuItem<String>>((String value) {
//                                   return DropdownMenuItem<String>(
//                                     value: value,
//                                     child: Text(value.toUpperCase()),
//                                   );
//                                 }).toList(),
//                               ),
//                             ],
//                           ),
//                         ),
//                         loginState.fieldShow
//                             ? FadeInRight(
//                           child: Padding(
//                             padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
//                             child: TextFormField(
//                               key: const ValueKey('phoneField'), // 🔑 Add unique key
//                               controller: loginState.numberController,
//                               keyboardType: TextInputType.number,
//                               maxLength: 10,
//                               decoration: InputDecoration(
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                   borderSide: const BorderSide(width: 1, color: Colors.green),
//                                 ),
//                                 labelText: 'enterMobNum'.tr,
//                                 prefixIcon: const Padding(
//                                   padding: EdgeInsets.only(right: 10),
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Text('  🇮🇳'),
//                                       SizedBox(width: 5),
//                                       Text('+91'),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                               style: const TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.normal,
//                                 color: Colors.black,
//                               ),
//                               validator: (input) {
//                                 if (input!.isEmpty) {
//                                   return "fieldNotEmpty".tr;
//                                 } else if (input.length != 10) {
//                                   return "validNumber".tr;
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         )
//                             : FadeInRight(
//                           child: Padding(
//                             padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
//                             child: TextFormField(
//                               key: const ValueKey('emailField'), // 🔑 Different key
//                               controller: loginState.emailController,
//                               keyboardType: TextInputType.emailAddress,
//                               decoration: InputDecoration(
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                   borderSide: const BorderSide(width: 1, color: Colors.green),
//                                 ),
//                                 labelText: 'enterEmailId'.tr,
//                                 prefixIcon:
//                                 const Icon(Icons.email, color: Colors.green),
//                               ),
//                               style: const TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.normal,
//                                 color: Colors.black,
//                               ),
//                               validator: (input) {
//                                 if (input!.isEmpty) {
//                                   return "fieldNotEmpty".tr;
//                                 }
//                                 if (!GetUtils.isEmail(input)) {
//                                   return "Please enter a valid email";
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               if(Platform.isIOS )
//                               SrankButton(
//                                 text: 'Skip'.tr,
//                                 onPressed: () {
//                                   Get.toNamed('/home');
//                                 },
//                               ),
//                               SrankButton(
//                                 text: 'continue'.tr,
//                                 onPressed: () {
//                                   _onLogin(context, loginState);
//                                 },
//                               ),
//                             ],
//                           ),
//                         Padding(
//                           padding: const EdgeInsets.only(right: 28.0, left: 28),
//                           child: Row(
//                             children: [
//                               CustomTextButton(
//                                 text: 'signup'.tr,
//                                 onPressed: () {
//                                   Get.offNamed('/registration');
//                                 },
//                               ),
//                               const Expanded(child: SizedBox()),
//                               CustomTextButton(
//                                 text: loginState.text,
//                                 onPressed: () {
//                                   loginState.toggleText();
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                         const TermsCondition()
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   void _onLogin(BuildContext context, LoginState loginState) {
//     if (loginState.validateLoginForm()) {
//       if (loginState.fieldShow) {
//         loginState.loginWithOtp(context, loginState.numberController.text, true);
//       } else {
//         loginState.loginWithOtp(context, loginState.emailController.text, true);
//       }
//     }
//   }
// }