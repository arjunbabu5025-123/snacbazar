import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class LotteryInfoCard extends StatelessWidget {
  const LotteryInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.purple.shade50, // ✅ हल्का बैकग्राउंड
        border: Border.all(
          color: Colors.purple,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "grandGiftLotteryInfo".tr,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.purple, // ✅ Highlighted heading
            ),
          ),
          SizedBox(height: 10),
          Text(
            "hundredReferralsRequired".tr,
            style: TextStyle(color: Colors.black87),
          ),
          Text(
            "tenWinnersPerState".tr,
            style: TextStyle(color: Colors.black87),
          ),
          Text(
            "prizesInfo".tr,
            style: TextStyle(color: Colors.black87),
          ),
          SizedBox(height: 10),
          Text(
            "lotteryManagedInApp".tr,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
