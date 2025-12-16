import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../Comptech.dart';
import '../../Model/Dynamic/User.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';
import 'BackEnd/redeem_provider.dart';
import 'widgets/referral_highlight_banner.dart';
import 'widgets/coins_balance_card.dart';
import 'widgets/tabs_nav.dart';
import 'widgets/ad_banner_card.dart';
import 'widgets/generic_reward_card.dart';
import 'widgets/lottery_info_card.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final User user = arguments['/user'];

    return Scaffold(
      extendBodyBehindAppBar: true, // background behind AppBar
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "🎁 SrankBazaar Rewards",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
            shadows: [
              Shadow(
                  color: Colors.black54, blurRadius: 6, offset: Offset(1, 2)),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              FontAwesomeIcons.history,
              color: Colors.white,
            ),
            tooltip: "Redeem History",
            onPressed: () => Get.toNamed('/refer/redeem'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 🔹 Fullscreen Lottie Background
          Positioned.fill(
            child: Lottie.asset(
              "assets/lottie/Background_shooting_star.json",
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 Scrollable Foreground Content
          SafeArea(
            child: Consumer<RewardsProvider>(
              builder: (context, provider, _) {
                final hasBusiness = context.read<UserProvider>().hasBusiness;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ReferralHighlightBanner(),
                            const SizedBox(height: 20),
                            CoinsBalanceCard(coins: user.referPoints),
                            const SizedBox(height: 20),
                            const TabsNav(),
                            const SizedBox(height: 20),
                            if (hasBusiness)
                              ..._buildAdBanners(user)
                            else
                              ..._buildRewards(user),
                            const SizedBox(height: 40),
                            Center(
                              child: Text(
                                "✨ Keep Earning & Redeem Amazing Rewards ✨",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.85),
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAdBanners(User user) {
    return [
      _buildSectionTitle("📢 Ad Banner Placements"),
      const SizedBox(height: 12),
      AdBannerCard(
          coins: 500,
          description: "Eligible for 1-month free Ad Banner placement.",
          user: user),
      AdBannerCard(
          coins: 1200,
          description: "Eligible for 3-months free Ad Banner placement.",
          user: user),
      AdBannerCard(
          coins: 2200,
          description: "Eligible for 6-months free Ad Banner placement.",
          user: user),
    ];
  }

  /// 🔹 Rewards for users without business
  List<Widget> _buildRewards(User user) {
    return [
      _buildSectionTitle("🎲 Lottery & Special Rewards"),
      const SizedBox(height: 12),
      GenericRewardCard(
        title: "Claim Referral Bonanza",
        coins: 10,
        description:
            "Claim Smart Watch, Earbuds etc. Requires 10 successful referrals and 10 Coins.",
        icon: "🏆",
        user: user,
      ),
      GenericRewardCard(
        title: "Lottery Entry Ticket",
        coins: 500,
        description: "Redeem for one entry into the SrankBazaar Lottery.",
        icon: "🎟️",
        user: user,
      ),
      const LotteryInfoCard(),
    ];
  }

  /// 🔹 Section Title Widget
  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        shadows: [
          Shadow(color: Colors.black45, blurRadius: 6, offset: Offset(1, 2)),
        ],
      ),
    );
  }
}
