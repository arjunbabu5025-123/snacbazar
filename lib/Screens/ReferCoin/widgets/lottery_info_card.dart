import 'package:flutter/material.dart';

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
        children: const [
          Text(
            "🎁 Grand Gift Lottery Info",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.purple, // ✅ Highlighted heading
            ),
          ),
          SizedBox(height: 10),
          Text(
            "👉 100 successful referrals required.",
            style: TextStyle(color: Colors.black87),
          ),
          Text(
            "👉 10 winners per state.",
            style: TextStyle(color: Colors.black87),
          ),
          Text(
            "👉 Prizes: TVs, Phones, Watches.",
            style: TextStyle(color: Colors.black87),
          ),
          SizedBox(height: 10),
          Text(
            "Participation managed in the SrankBazaar app.",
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
