import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:srankbazaar/Comptech.dart';
import '../../Constant/ConstantColor.dart';
import '../../CustomWidget/TextFieldaddBusiness.dart';
import '../../RenderWidget/TermsCondition.dart';
import 'Component.dart';
import 'SignupProvider.dart';

class SignIn extends StatelessWidget {
  SignIn({Key? key}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final provider = Provider.of<SignInProvider>(context);
    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              CustomColor.topBars,
              Colors.white,
              Colors.white,
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: FadeInUp(
              child: Column(   // ✅ Use Column directly, no Expanded
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // 🔹 Logo
                  Center(child: logo(size.height, size.width)),

                    SizedBox(
                        height: Platform.isIOS? 180: 250,
                        child: aboutApp(size.height)),

                  richText(mess: 'Login'),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SranKText(TxtName: 'Email or Phone Number*', Txtsize: 14),
                    ],
                  ),
                  // 🔹 TextField
                  emailMobileTextField(context, provider),
              
                  const SizedBox(height: 45),
              
                  // 🔹 Terms & Conditions
                  const TermsCondition(),
                ],
              ),
            ),
          ),

        ),
      ),
    );
  }

  // ---------------- Widgets ----------------

  Widget emailMobileTextField(BuildContext context, SignInProvider provider) {
    return AutofillGroup(
      child: Column(
        children: [
          FromTextField(
            prefixIcon: provider.isEmail
                ? Icons.email
                : provider.isPhone
                ? Icons.phone
                : Icons.perm_identity,
            controller: provider.emailPhoneController,
            hintText: 'Phone Number or Email',
            onChanged: (value) {
              provider.updateEmailPhone(value);
            },
            errorText: provider.errorMessage,
            autofillHints:  [
              AutofillHints.email,
              AutofillHints.telephoneNumber
            ],
          ),
          const SizedBox(height: 10),
          signInButton(
            onTap: () {
              provider.errorEmailPhone();
              if (provider.isValid) {
                provider.loginWithOtp(
                    context,
                    provider.emailPhoneController.text,
                    true
                );
              }
            },
            text: 'Sign In',
            isEnabled: provider.isValid,
          ),
          const SizedBox(height: 20),
          buildFooter(
            'Don’t have an account? ',
            'Sign Up here',
            onTap: () => Get.offNamed(Routes.registration,arguments: {
              '/data': provider.emailPhoneController.text,
              '/isEmail': provider.isEmail,
              '/isPhone': provider.isPhone,
            }),
          ),
        ],
      ),
    );
  }



}
