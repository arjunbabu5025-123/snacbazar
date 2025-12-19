import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:srankbazaar/Comptech.dart';

import '../../Constant/AppFonts.dart';
import '../../Constant/ConstantString.dart';

Widget logo(double height_, double width_) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Logo
        SizedBox(
          height: height_ / 16,
          child: Image.asset('assets/SrankBazaar.png'),
        ),

        // ✅ Skip button
        SizedBox(
          height: 40,
          child: SkipButton(
            onTap: () => Get.offNamed(Routes.home),
          ),
        ),
      ],
    ),
  );
}

Widget aboutApp(double height) {
  final double boxHeight =
      height * 0.28; // responsive height (28% of screen height)

  return SizedBox(
    height: boxHeight,
    child: CarouselSlider.builder(
      itemCount: listOfItems.length,
      itemBuilder: (context, index, realIndex) {
        final item = listOfItems[index];
        return RichText(
          text: TextSpan(
            children: [
              // Title Span
              TextSpan(
                text: "${item.title}\n\n",
                style: TextStyle(
                  fontSize: boxHeight * 0.09, // responsive font size
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              // Subtitle Span
              TextSpan(
                text: item.subTitle,
                style: GoogleFonts.inter(
                  fontSize: boxHeight * 0.07, // responsive font size
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                  height: 1.4, // line height
                ),
              ),
            ],
          ),
          maxLines: 10,
          overflow: TextOverflow.ellipsis,
        );
      },
      options: CarouselOptions(
          autoPlay: true,
          enlargeCenterPage: true,
          viewportFraction: 1,
          height: boxHeight),
    ),
  );
}

Widget signInButton({
  required VoidCallback onTap,
  required String text,
  required bool isEnabled,
}) {
  return SizedBox(
    width: double.infinity,
    height: 50, // ✅ fixed height
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isEnabled ? CustomColor.hometopBars : CustomColor.topBars,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
      ),
      onPressed: onTap,
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 16.0,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

Widget buildFooter(String accountType, String mess, {VoidCallback? onTap}) {
  return Center(
    child: Text.rich(
      TextSpan(
        style: GoogleFonts.inter(
          fontSize: 12.0,
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: accountType,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: mess,
            style: TextStyle(
              color:
                  Colors.green.shade700, // ✅ CustomColor.primaryColor.shade600
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap, // 👈 Tap handler
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
  );
}

Widget richText({required String mess}) {
  return Text(
    mess,
    style: AppFonts.roboto(
      size: 24,
      weight: FontWeight.w800,
      color: CustomColor.primaryColor.shade500,
    ),
  );
}

class SkipButton extends StatelessWidget {
  final VoidCallback onTap;

  const SkipButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2), // Transparent effect
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.white.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: const Offset(2, 2),
            )
          ],
        ),
        child: Text(
          "Skip",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: CustomColor.jobtopBars,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
