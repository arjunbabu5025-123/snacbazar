import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import '../BackEnd/redeem_provider.dart';

class TabsNav extends StatelessWidget {
  const TabsNav({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RewardsProvider>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTab(
          context,
          title: context.watch<UserProvider>().hasBusiness
              ? "adBannerRewards".tr
              : "lotteryAndMore".tr,
          isSelected: provider.selectedTab == 0,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.green.withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color:
                isSelected ? Colors.white : Colors.grey, // ✅ modern text color
          ),
        ),
      ),
    );
  }
}
