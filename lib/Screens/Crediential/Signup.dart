// import 'package:animate_do/animate_do.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:provider/provider.dart';
// import '../../Constant/ConstantString.dart';
// import '../../CustomWidget/PhoneNumber.dart';
// import '../../CustomWidget/SrankButton.dart';
// import '../../CustomWidget/SrankFormField.dart';
// import '../../CustomWidget/SrankTextButton.dart';
// import '../../RenderWidget/TermsCondition.dart';
// import '../../StateManagement/LoginProvider.dart';
//
// class Signup1 extends StatefulWidget {
//   const Signup1({Key? key}) : super(key: key);
//
//   @override
//   State<Signup1> createState() => _SignupState();
// }
//
// class _SignupState extends State<Signup1> {
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final loginState = Provider.of<LoginState>(context, listen: false);
//
//       final args = Get.arguments as Map<String, dynamic>?;
//       if (args != null && args['refer_code'] != null) {
//         loginState.referController.text = args['refer_code'];
//       }
//     });
//   }
//
//
//
//   Widget animation(int index, int delay, Widget child) {
//     return index == 1
//         ? FadeInDown(
//       delay: Duration(milliseconds: delay),
//       child: child,
//     )
//         : FadeInUp(
//       delay: Duration(milliseconds: delay),
//       child: child,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     var size = MediaQuery.of(context).size;
//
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
//                   // PageView with dynamic size
//                   SizedBox(
//                     height: size.height * 0.35,
//                     child: PageView.builder(
//                       controller: loginState.pageController,
//                       itemCount: listOfItems.length,
//                       onPageChanged: (newIndex) {
//                         loginState.updateIndex(newIndex);
//                       },
//                       physics: const BouncingScrollPhysics(),
//                       itemBuilder: (context, index) {
//                         return Container(
//                           width: size.width,
//                           child: Column(
//                             children: [
//                               // Image section with animation
//                               Container(
//                                 margin: const EdgeInsets.fromLTRB(5, 0, 5, 5),
//                                 width: size.width,
//                                 height: size.height * 0.2,
//                                 child: animation(
//                                   index,
//                                   100,
//                                   Image.asset(
//                                     listOfItems[index].img,
//                                     fit: BoxFit.contain,
//                                   ),
//                                 ),
//                               ),
//                               // Title Text
//                               Expanded(
//                                 child: Padding(
//                                   padding: const EdgeInsets.only(top: 10, bottom: 10),
//                                   child: animation(
//                                     index,
//                                     300,
//                                     Text(
//                                       listOfItems[index].title,
//                                       textAlign: TextAlign.center,
//                                       style: const TextStyle(
//                                         fontSize: 10,
//                                         color: Colors.blue,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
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
//                                     fontSize: 14, // Increased from 8 for better readability
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   // Form Section
//                   Form(
//                     key: loginState.signupFormKey, // Use separate key for signup
//                     child: Column(
//                       children: <Widget>[
//                         Text(
//                           'Just One Step Away'.tr,
//                           style: const TextStyle(
//                             letterSpacing: 2,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 20,
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         SrankFormTextFiled(
//                           textEditingController: loginState.nameController,
//                           icon: const Icon(Icons.person),
//                           labelText: "enterYourName".tr,
//                           keyboardType:TextInputType.name,
//                         ),
//                         const SizedBox(height: 10),
//                         SrankFormFiledEmail(
//                           textEditingController: loginState.emailController,
//                           icon: const Icon(Icons.email),
//                           labelText: "enterEmailId".tr,
//                           keyboardType:TextInputType.emailAddress,
//                         ),
//
//                         const SizedBox(height: 10),
//                         SrankPhoneNumber(
//                           textEditingController: loginState.numberController,
//                           keyboardType:TextInputType.number,
//                         ),
//                         const SizedBox(height: 10),
//                         SrankFormTextFiled(
//                           textEditingController: loginState.referController,
//                           icon: const Icon(Icons.card_giftcard),
//                           labelText: "Refer Code".tr,
//                           keyboardType:TextInputType.name,
//                           valid: true,
//                         ),
//                         const SizedBox(height: 10),
//                         SrankButton(
//                           text: 'createAccount'.tr,
//                           onPressed: () {
//                             _onSignup(loginState, context);
//                           },
//                         ),
//                         const SizedBox(height: 10),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 28.0),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 'existingUser'.tr,
//                                 style: const TextStyle(
//                                   color: Colors.black,
//                                   fontSize: 16,
//                                 ),
//                               ),
//                               CustomTextButton(
//                                 text: 'loginWithOTP'.tr,
//                                 onPressed: () {
//                                   Navigator.pushReplacementNamed(context, '/login');
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                         const TermsCondition(),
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
//   void _onSignup(LoginState loginState, BuildContext context) {
//     if (loginState.validateSignupForm()) {
//       loginState.signupWithOtp(
//           context,
//           loginState.nameController.text,
//           loginState.emailController.text,
//           loginState.numberController.text,
//           loginState.referController.text,
//           true
//       );
//     }
//   }
// }
