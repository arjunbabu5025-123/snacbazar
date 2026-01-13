import 'package:flutter/material.dart';

class ProfileCircleProgress extends StatelessWidget {
  final int completedSteps;
  final int totalSteps;

  const ProfileCircleProgress({
    super.key,
    required this.completedSteps,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = completedSteps / totalSteps;
    final int percent = (progress * 100).toInt();

    final Color progressColor =
    percent == 100 ? Colors.green : Colors.orange;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 4,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(progressColor),
              ),
              Text(
                "$percent%",
                style: const TextStyle(
                  fontSize: 8,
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
