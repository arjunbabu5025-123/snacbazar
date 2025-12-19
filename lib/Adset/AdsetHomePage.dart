import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../CustomWidget/CustomDivider.dart';
import '../RenderWidget/CustomRender.dart';
import 'AdsetProvider/AdsetProvider.dart';
import 'AdsetProvider/AdsetProviderHome.dart';

class Adsethomepage extends StatelessWidget {
  const Adsethomepage({super.key});

  @override
  Widget build(BuildContext context) {
    final greenColor = Colors.green.shade700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SrankBazaar Adset'),
        backgroundColor: greenColor,
        elevation: 2,
      ),
      body: FutureBuilder(
        future: context.read<Adsetproviderhome>().fetchAdsetPrice(),
        builder: (context, snapshot) {
          return SingleChildScrollView(
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Consumer<Adsetproviderhome>(
                    builder: (context, provider, _) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Package Details',
                                  style: TextStyle(
                                    color: greenColor,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 2),
                                        blurRadius: 3,
                                        color: greenColor.withOpacity(0.6),
                                      )
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: provider.changerPac,
                                  icon: Icon(
                                    provider.dataPac
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: greenColor,
                                    size: 26,
                                  ),
                                  label: Text(
                                    provider.dataPac
                                        ? "View Less"
                                        : "View More",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: greenColor,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    backgroundColor:
                                        greenColor.withOpacity(0.15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 1,
                                  ),
                                ),
                              ],
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              child: provider.dataPac
                                  ? _adsetPrice(
                                      context, provider) // Your widget method
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // 🔷 Image Section
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                      color: Colors.white,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/logo/Imageadset .png',
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Consumer<Adsetproviderhome>(
                    builder: (context, provider, _) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Upload Adset',
                                  style: TextStyle(
                                    color: greenColor,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 2),
                                        blurRadius: 3,
                                        color: greenColor.withOpacity(0.6),
                                      )
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: provider.changer,
                                  icon: Icon(
                                    provider.data
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: greenColor,
                                    size: 26,
                                  ),
                                  label: Text(
                                    provider.data ? "View Less" : "View More",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: greenColor,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    backgroundColor:
                                        greenColor.withOpacity(0.15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Column(
                              children: [
                                Text(
                                  '(Advertisement Setup)',
                                  style: TextStyle(
                                    color: greenColor,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const Text(
                                  '* We are excited to showcase your business to our community.',
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              child: provider.data
                                  ? _readMe(context)
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _AddList(context),
    );
  }

  SafeArea _AddList(BuildContext context) {
    return SafeArea(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: buildCard(
              context,
              imageUrl: "assets/images/upload-file.png",
              buttonColor: Colors.blue.shade600,
              buttonText: "Upload New Adset",
              buttonIcon: FontAwesomeIcons.briefcase,
              description:
                  "Personal & Business promotion by uploading the AdSet Banner.",
              onPressed: () {
                Provider.of<AdsetProvider>(context, listen: false)
                    .clearAllFields();
                Get.offNamed('/adsetUpload');
              },
            ),
          ),
          Expanded(
            child: buildCard(
              context,
              imageUrl: "assets/images/history-36.png",
              buttonColor: Colors.green.shade600,
              buttonText: "View Adset History",
              // ignore: deprecated_member_use
              buttonIcon: FontAwesomeIcons.cogs,
              description: "View your previous adset submission history:",
              onPressed: () {
                Get.toNamed('/adsetHistory');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _readMe(BuildContext context) {
    final greenColor = Colors.green.shade700;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 25),

          /// Upload Adset Section
          Text(
            'Want to Upload Adset?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Post Your Ad in your local Area or any Blocks/Districts/States Digitally to reach more People in Lowest cost.',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 24),

          /// Key Advantages
          Text(
            'Key Advantages:',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text:
                      'Adsets, commonly associated with online advertising platforms like Facebook, have several advantages:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '\n\n✔ Budget Control: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Adsets enable you to set budgets at a granular level, allowing better control over your advertising expenses for each audience segment.',
                ),
                TextSpan(
                  text: '\n\n✔ Ad Creative Testing: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'By creating multiple adsets, you can test different ad creatives, copy, and visuals to identify what resonates best with your target audience.',
                ),
                TextSpan(
                  text: '\n\n✔ Placement Optimization: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Adsets let you choose where your ads appear, optimizing placements for better performance on various platforms or devices.',
                ),
                TextSpan(
                  text: '\n\n✔ Targeted Audience: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Adsets allow you to define specific audience segments based on demographics, interests, and behaviors, ensuring your ads reach a relevant audience.',
                ),
                TextSpan(
                  text: '\n\n✔ Scheduling: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'You can schedule adsets to run at specific times, ensuring your ads are displayed when your target audience is most active.',
                ),
                TextSpan(
                  text: '\n\n✔ Objective Alignment: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Adsets align with specific campaign objectives, allowing you to tailor each adset to achieve a particular goal, such as website visits, conversions, or engagement.',
                ),
                TextSpan(
                  text: '\n\n✔ Performance Monitoring: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Managing adsets separately allows you to monitor and analyze the performance of each audience segment, providing insights for ongoing optimization.',
                ),
                TextSpan(
                  text: '\n\n✔ Flexibility: ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text:
                      'Adsets provide flexibility to customize targeting options, bid strategies, and ad formats based on the characteristics of each audience segment.',
                ),
              ],
            ),
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 25),

          /// More Business Info Section
          Text(
            'Enhanced Business Information',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Srank Bazaar allows you to provide detailed information about your business, such as contact details, business hours, services offered, and customer reviews. This comprehensive information helps potential customers make informed decisions.',
            style: TextStyle(fontSize: 17, color: Colors.black87, height: 1.4),
          ),
          const SizedBox(height: 24),
          Text(
            'More Key Benefits:',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          ...[
            '* SrankBazaar provides consistent and accurate information about your business.',
            '* SrankBazaar positively impacts your local search rankings.',
            '* We allow you to categorize your business appropriately.',
            '* This targeted approach can lead to more qualified leads.',
          ].map((text) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: greenColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                            fontSize: 17, color: Colors.black87, height: 1.3),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 24),
          Text(
            'Customer Reviews and Feedback',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Business directories often include a review and rating system. Positive reviews can attract more customers, while negative feedback can provide valuable insights for improving your products or services.',
            style: TextStyle(fontSize: 17, color: Colors.black87, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _adsetPrice(BuildContext context, Adsetproviderhome provider) {
    return SingleChildScrollView(
      child: Column(
        children: [
          adSetPriceCard(
            context: context,
            title: "AdSet Banner (Top)",
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 1 jpg.jpg',
            size: "1000 x 450 pixels",
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Top Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Top Banner"),
            color: Colors.green,
          ),
          adSetPriceCard(
            context: context,
            title: "AdSet Banner (Middle)",
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset poster 1 psd 07-10-23 jpg.jpg',
            size: "600 x 600 pixels",
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Middle Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Middle Banner"),
            color: Colors.teal,
          ),
          adSetPriceCard(
            context: context,
            title: "AdSet Banner (Bottom)",
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 2 jpg.jpg',
            size: "1000 x 450 pixels",
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Bottom Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Bottom Banner"),
            color: Colors.deepOrange,
          ),
          adSetPriceCard(
            context: context,
            title: "Business Category",
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 1 jpg.jpg',
            size: "1000 x 450 pixels",
            oneMonthPrice:
                provider.getPrice('1 Month', "For Category", "Category"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Category", "Category"),
            color: Colors.indigo,
          ),
          const SizedBox(height: 20),
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(
                child: Text(
                  "Note: GST will be applicable as per the Government's norms.",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget adSetPriceCard({
    required BuildContext context,
    required String title,
    required String imagePath,
    required String size,
    required String? oneMonthPrice,
    required String? threeMonthPrice,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: color, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Title & Preview
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          content: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(imagePath),
                          ),
                          actions: [
                            IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.green),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      // ignore: deprecated_member_use
                      backgroundColor: color.withOpacity(0.8),
                    ),
                    icon: const Icon(Icons.image, size: 18),
                    label: const Text("Preview"),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Center(
                child: Text(
                  "Banner Size: $size",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const CustomDivider(),
              const SizedBox(height: 6),

              // 🔹 Price Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Column(
                  children: [
                    _priceRow("One Month", oneMonthPrice!),
                    const SizedBox(height: 8),
                    _priceRow("Three Months", threeMonthPrice!),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String duration, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "$duration:",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        Text(
          "₹ $price",
          style: const TextStyle(fontSize: 15, color: Colors.black),
        ),
      ],
    );
  }
}
