import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../Constant/ConstantColor.dart';
import '../../CustomWidget/SrankText.dart';
import '../../CustomWidget/TextFieldaddBusiness.dart';
import '../../RenderWidget/TermsCondition.dart';
import '../../Route/RoutesNames.dart';
import 'Component.dart';
import 'SignupProvider.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    if (args is Map && args['/data'] != null) {
      final poster = args['/data'];
      final loginState = Provider.of<Signupprovider>(context, listen: false);
      if (args['/isPhone']) {
        loginState.phoneController.text = poster;
      }
      if (args['/isEmail']) {
        loginState.emailController.text = poster;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loginState = Provider.of<Signupprovider>(context, listen: false);

      final args = Get.arguments as Map<String, dynamic>?;
      if (args != null && args['refer_code'] != null) {
        loginState.referController.text = args['refer_code'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
          child: FadeInUp(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    logo(size.height, size.width),
                    if (!isKeyboardOpen)
                      SizedBox(
                        height: 180,
                        child: aboutApp(size.height * 0.9),
                      ),
                    richText(mess: 'registration'.tr),
                    const SizedBox(height: 20),
                    SignUpForm(),
                    const SizedBox(height: 10),
                    buildFooter(
                      'haveAnAccount'.tr,
                      'signInHere'.tr,
                      onTap: () => Get.offNamed(Routes.login),
                    ),
                    const SizedBox(height: 20),
                    const TermsCondition(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SignUpForm extends StatelessWidget {
  final double textSize = 14;

  const SignUpForm({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<Signupprovider>(context);
    provider.referAddLink();
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SranKText(TxtName: 'nameRequired'.tr, Txtsize: textSize),
          FromTextField(
            controller: provider.nameController,
            hintText: "name".tr,
            prefixIcon: Icons.person,
            errorText:
                provider.shouldShowErrors ? provider.fieldErrors['name'] : null,
            keyboardType: TextInputType.name,
            onChanged: (_) => provider.validateSingleField('name'),
            autofillHints: const [AutofillHints.name],
          ),
          SranKText(TxtName: 'phoneNumberRequired'.tr, Txtsize: textSize),
          FromTextField(
            controller: provider.phoneController,
            hintText: "phone".tr,
            prefixIcon: Icons.phone_android_outlined,
            errorText: provider.shouldShowErrors
                ? provider.fieldErrors['phone']
                : null,
            keyboardType: TextInputType.phone,
            onChanged: (_) => provider.validateSingleField('phone'),
            autofillHints: const [AutofillHints.telephoneNumber],
          ),
          SranKText(TxtName: 'emailOptional'.tr, Txtsize: textSize),
          FromTextField(
            controller: provider.emailController,
            hintText: "email".tr,
            prefixIcon: Icons.email_outlined,
            errorText: provider.shouldShowErrors
                ? provider.fieldErrors['email']
                : null,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => provider.validateSingleField('email'),
            autofillHints: const [AutofillHints.email],
          ),
          SranKText(TxtName: 'referCodeOptional'.tr, Txtsize: textSize),
          FromTextField(
            controller: provider.referController,
            hintText: "referCode".tr,
            prefixIcon: Icons.card_giftcard,
            errorText: null,
            keyboardType: TextInputType.text,
            autofillHints: const [AutofillHints.username],
          ),
          const SizedBox(height: 20),
          signInButton(
            isEnabled: provider.isFormValidForButton,
            text: 'signUp'.tr,
            onTap: () {
              if (provider.validateFields()) {
                provider.signupWithOtp(
                    context,
                    provider.nameController.text,
                    provider.emailController.text,
                    provider.phoneController.text,
                    provider.referController.text,
                    true);
              }
            },
          ),
        ],
      ),
    );
  }
}
