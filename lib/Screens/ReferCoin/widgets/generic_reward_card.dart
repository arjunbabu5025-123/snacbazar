import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:srankbazaar/Comptech.dart';

import '../../../CustomWidget/AlertDialog.dart';
import '../../../Model/Dynamic/User.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import '../BackEnd/ReferHelper.dart';

class GenericRewardCard extends StatelessWidget {
  final String title;
  final int coins;
  final String description;
  final String icon;
  final User user;

  const GenericRewardCard({
    super.key,
    required this.title,
    required this.coins,
    required this.description,
    required this.icon,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.transparent, // Transparent background
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon / Emoji
          Text(
            icon,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(width: 14),

          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$coins Coins",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Redeem button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.greenAccent.shade400,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              final userPoints = int.tryParse(user.referPoints) ?? 0;
              if (userPoints <= coins) {
                SrankBazaar.redeemPoints(
                        user.srankId, ReferHelper.purposeUser(coins))
                    .then((response) {
                  if (response!.statusCode == 200) {
                    final data = jsonDecode(response.body);
                    if (data['status']) {
                      showConfirmationDialog(
                        context: context,
                        title: '🎉${data['message']}',
                        message:
                            'You have successfully redeemed $coins coins for $title.',
                      );
                      context
                          .read<UserProvider>()
                          .fetchUserData(localUpdate: true);
                    } else {
                      showConfirmationDialog(
                        context: context,
                        title: '⚠️ ${data['message']}',
                        message: 'You need $coins coins to redeem $title.',
                      );
                    }
                  }
                });
              } else {
                showConfirmationDialog(
                  context: context,
                  title: '⚠️ Not enough coins to redeem.',
                  message: 'You need $coins coins to redeem $title.',
                );
              }
            },
            child: const Text("Redeem"),
          ),
        ],
      ),
    );
  }
}
