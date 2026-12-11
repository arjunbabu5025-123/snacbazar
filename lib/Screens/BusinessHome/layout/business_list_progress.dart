import 'package:flutter/material.dart';

class ProfileCircleProgress extends StatelessWidget {
  final int percentage;

  const ProfileCircleProgress({
    super.key,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = percentage / 100;

    String message;
    Color progressColor;

    if (percentage == 100) {
      message = "Profile Complete";
      progressColor = Colors.green;
    } else if (percentage >= 80) {
      message = "Almost Done";
      progressColor = Colors.blue;
    } else if (percentage >= 50) {
      message = "Keep Going";
      progressColor = Colors.orange;
    } else {
      message = "Incomplete";
      progressColor = Colors.red;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 5,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(progressColor),
              ),
              Text(
                "$percentage%",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

      ],
    );
  }
}