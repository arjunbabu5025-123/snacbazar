import 'package:lottie/lottie.dart';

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
        title: Text(
          "srankBazaarRewards".tr,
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
            icon: const FaIcon(
              FontAwesomeIcons.history,
              color: Colors.white,
            ),
            tooltip: "redeemHistory".tr,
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
                                "keepEarningMessage".tr,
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
      _buildSectionTitle("adBannerPlacements".tr),
      const SizedBox(height: 12),
      AdBannerCard(
          coins: 500,
          description: "eligibleOneMonthBanner".tr,
          user: user),
      AdBannerCard(
          coins: 1200,
          description: "eligibleThreeMonthBanner".tr,
          user: user),
      AdBannerCard(
          coins: 2200,
          description: "eligibleSixMonthBanner".tr,
          user: user),
    ];
  }

  /// 🔹 Rewards for users without business
  List<Widget> _buildRewards(User user) {
    return [
      _buildSectionTitle("lotteryAndSpecialRewards".tr),
      const SizedBox(height: 12),
      GenericRewardCard(
        title: "claimReferralBonanza".tr,
        coins: 10,
        description:
            "claimSmartGadgets".tr,
        icon: "🏆",
        user: user,
      ),
      GenericRewardCard(
        title: "lotteryEntryTicket".tr,
        coins: 500,
        description: "redeemLotteryEntry".tr,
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
