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