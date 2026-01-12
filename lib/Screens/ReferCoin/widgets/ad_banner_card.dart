import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import '../../../CustomWidget/AlertDialog.dart';
import '../../../Model/Dynamic/User.dart';
import '../../../SrankBazaar.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import '../BackEnd/ReferHelper.dart';

class AdBannerCard extends StatelessWidget {
  final int coins;
  final String description;
  final User user;
  const AdBannerCard({
    super.key,
    required this.coins,
    required this.description,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          // 🎖️ Coins Circle
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.green.shade100,
            child: Text(
              "$coins",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // 📖 Description + Subtitle
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),

          // 🎯 Redeem Button
          ElevatedButton(
            onPressed: () {
              final userPoints = int.tryParse(user.referPoints) ?? 0;
              if (userPoints >= coins) {
                SrankBazaar.redeemPoints(
                        user.srankId, ReferHelper.purposeBanner(coins))
                    .then((response) {
                  if (response!.statusCode == 200) {
                    final data = jsonDecode(response.body);
                    if (data['status']) {
                      showConfirmationDialog(
                        context: context,
                        title: '🎉${data['message']}',
                        message:
                            'You have successfully redeemed $coins coins for $description.',
                      );
                      context
                          .read<UserProvider>()
                          .fetchUserData(localUpdate: true);
                    } else {
                      showConfirmationDialog(
                        context: context,
                        title: '⚠️ ${data['message']}',
                        message:
                            'You need $coins coins to redeem $description.',
                      );
                    }
                  }
                });
              } else {
                showConfirmationDialog(
                  context: context,
                  title: 'notEnoughCoins'.tr,
                  message: 'You need $coins coins to redeem $description.',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
            ),
            child: Text(
              "redeem".tr,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
