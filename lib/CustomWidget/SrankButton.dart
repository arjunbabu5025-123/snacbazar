import 'package:flutter/material.dart';

class SrankButton extends StatelessWidget {
  final Color backColor;
  final Color textColor;
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;

  const SrankButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backColor = Colors.green,
    this.textColor = Colors.white,
    this.width,
    this.height = 40,
    this.borderRadius = 40,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            backColor.withOpacity(0.9),
            backColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: backColor.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: Colors.white.withOpacity(0.2),
          highlightColor: Colors.white.withOpacity(0.1),
          onTap: onPressed,
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                fontSize: fontSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class SrankButtonAsync extends StatelessWidget {
  final Color backColor;
  final Color textColor;
  final String text;
  final Future<void> Function()? onPressed; // <-- FIXED
  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;

  const SrankButtonAsync({
    super.key,
    required this.text,
    required this.onPressed,
    this.backColor = Colors.green,
    this.textColor = Colors.white,
    this.width,
    this.height = 40,
    this.borderRadius = 40,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            backColor.withOpacity(0.9),
            backColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: backColor.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: Colors.white.withOpacity(0.2),
          highlightColor: Colors.white.withOpacity(0.1),
          onTap: () async {
            if (onPressed != null) {
              await onPressed!();   // <-- Now async works
            }
          },
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                fontSize: fontSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class SrankButton1 extends StatelessWidget {
  final Color backColor;
  final Color textColor;
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;

  const SrankButton1({
    super.key,
    required this.text,
    required this.onPressed,
    this.backColor = Colors.green,
    this.textColor = Colors.white,
    this.width,
    this.height = 40,
    this.borderRadius = 40,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        label:  Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          elevation: 3,
        ),
      ),
    );
  }
}

Widget backNextButtons({
  required VoidCallback onBack,
  required VoidCallback onNext,
  String backText = 'Back',
  String nextText = 'Next',
  bool backShow = true,
  bool nextShow = true,
  Color primaryColor = Colors.green,
  double fontSize = 16,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      backShow?
      OutlinedButton.icon(
        icon: Icon(Icons.arrow_back, size: 18, color: primaryColor),
        label: Text(
          backText,
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.w500,
            fontSize: fontSize,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        onPressed: onBack,
      ):
      SizedBox(),

      // Next Button
      nextShow?
      ElevatedButton.icon(
        icon: Text(
          nextText,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        label: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          elevation: 2,
        ),
        onPressed: onNext,
      ):SizedBox(),
    ],
  );
}
