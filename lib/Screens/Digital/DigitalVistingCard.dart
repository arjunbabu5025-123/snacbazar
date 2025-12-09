import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import 'package:srankbazaar/Screens/ReferCoin/BackEnd/ReferHelper.dart';
import '../../CustomFunction.dart';
import 'DigitalVisitingFrame.dart';

class DigitVisitingCard extends StatelessWidget {
  DigitVisitingCard({super.key});

  final cards = [
    VisitingCardClassicGradient(),
    VisitingCardModernGradient(),
    VisitingCardImageOverlay(),
    VisitingCardCenteredGradient(),
    VisitingCardDiagonalGradient(),
    VisitingCardColorBlocks(),
    VisitingCardSunsetBottom(),
    VisitingCardModernBlue(),
    VisitingCardMinimalGradient(),
    VisitingCardDiagonalGradient10(),
  ];

  final designNames = [
    "Classic Gradient",
    "Modern Gradient",
    "Image Overlay",
    "Centered Gradient",
    "Diagonal Gradient",
    "Color Blocks",
    "Sunset Bottom",
    "Modern Blue",
    "Minimal Gradient",
    "Diagonal Gradient 10",
  ];

  // One ScreenshotController per card
  final List<ScreenshotController> controllers =
  List.generate(10, (_) => ScreenshotController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: const Text('Visiting Card'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Screenshot(
                    controller: controllers[index],
                    child: cards[index],
                  ),
                  _cardActions(context, index, controllers[index]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Action buttons under each card
  Widget _cardActions(BuildContext context, int index,
      ScreenshotController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade500, Colors.grey.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SranKText(TxtName: designNames[index], Txtsize: 15),
          Row(
            children: [
              // Share button
              InkWell(
                onTap: () => ReferHelper.sharePoster(context, controller),
                child: _actionButton(Icons.share),
              ),
              const SizedBox(width: 8),
              // Download button
              InkWell(
                onTap: () => downloadImage(context, index, controller),
                child: _actionButton(Icons.download),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Reusable action button widget
  Widget _actionButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.6),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Icon(icon, color: Colors.white, size: 16),
    );
  }

}