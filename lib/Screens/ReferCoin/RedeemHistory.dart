import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Comptech.dart';
import 'BackEnd/redeem_provider.dart';

class RedeemHistoryPage extends StatefulWidget {
  const RedeemHistoryPage({super.key});

  @override
  State<RedeemHistoryPage> createState() => _RedeemHistoryPageState();
}

class _RedeemHistoryPageState extends State<RedeemHistoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<RewardsProvider>(context, listen: false).fetchRedeemHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rewardsProvider = Provider.of<RewardsProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true, // ✅ background behind AppBar
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "📜 Redeem History",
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
      ),
      body: Stack(
        children: [
          // 🔹 Animated Background
          Positioned.fill(
            child: Lottie.asset(
              "assets/lottie/Background_shooting_star.json",
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 Foreground content
          SafeArea(
            child: rewardsProvider.isLoading
                ? const Center(child: PlatformProgress())
                : rewardsProvider.redeemHistory.isEmpty
                    ? const Center(
                        child: Text(
                          "No Redeem History Found 🕊️",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: rewardsProvider.redeemHistory.length,
                        itemBuilder: (context, index) {
                          final history = rewardsProvider.redeemHistory[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            child: ListTile(
                              leading: const Icon(Icons.card_giftcard,
                                  color: Colors.purple, size: 30),
                              title: Text(
                                history.purpose,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text(
                                "${history.date}",
                              ),
                              trailing: Text(
                                "-${history.pointsRedeemed} Coins",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
