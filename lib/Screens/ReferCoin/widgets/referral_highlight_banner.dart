import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class ReferralHighlightBanner extends StatelessWidget {
  const ReferralHighlightBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent, // ✅ background transparent
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.celebration, color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text(
                "exclusiveReferralBonanza".tr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "referFriendsReward".tr,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          // const SizedBox(height: 14),
          // Wrap(
          //   spacing: 10,
          //   runSpacing: 8,
          //   children: const [
          //     _RewardChip(icon: "⌚", text: "Smart Watch"),
          //     _RewardChip(icon: "🎧", text: "Premium Earbuds"),
          //     _RewardChip(icon: "🎁", text: "More Gadgets"),
          //   ],
          // ),
          // const SizedBox(height: 16),
          // ElevatedButton.icon(
          //   onPressed: () {},
          //   icon: const Icon(Icons.share),
          //   label: const Text("Start Referring Now"),
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: Colors.white,
          //     foregroundColor: Colors.blueAccent,
          //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(30),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
