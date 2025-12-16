import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';

import '../Comptech.dart';

class TermsCondition extends StatelessWidget {
  const TermsCondition({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 20, 20, 0),
            child: RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: 'By Continuing you are agreed to the ',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Terms & Conditions',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: color[600],
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Get.toNamed('/policy', arguments: {
                          '/url':
                              "https://srankbazaar.com/terms&conditions?hide=true"
                        });
                      },
                  ),
                  const TextSpan(
                    text: ' and ',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: color[600],
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Get.toNamed('/policy', arguments: {
                          '/url':
                              "https://srankbazaar.com/privacyPolicy?hide=true"
                        });
                      },
                  ),
                  const TextSpan(
                    text: ' of SrankBazaar.',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
