import 'package:flutter/material.dart';

import '../../../Constant/ConstantColor.dart';
import '../../../CustomWidget/SrankIconsButton.dart';
import '../../../CustomWidget/SrankText.dart';

Widget buildJobStatusCard({
  required String count,
  required String label,
  required Color iconColor,
  required Color textColor,
  required Color circleColor,
}) {
  return Container(
    constraints: const BoxConstraints(
      minWidth: 120,
      maxWidth: 150,
    ),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: CustomColor.jobbackgroundBar,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.green.withOpacity(0.1),
          blurRadius: 6,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SranKText(TxtName: count, Txtsize: 24),
              ),
            ),
            SrankIcon(icon: Icons.arrow_forward_ios, color: iconColor),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
