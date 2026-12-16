import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../CustomWidget/CustomDivider.dart';
import '../RenderWidget/CustomRender.dart';
import 'AdsetProvider/AdsetProvider.dart';
import 'AdsetProvider/AdsetProviderHome.dart';

class Adsethomepage extends StatefulWidget {
  const Adsethomepage({super.key});

  @override
  State<Adsethomepage> createState() => _AdsethomepageState();
}

class _AdsethomepageState extends State<Adsethomepage> {
  late final Future<void> _adsetPriceFuture;

  @override
  void initState() {
    super.initState();
    _adsetPriceFuture = context.read<Adsetproviderhome>().fetchAdsetPrice();
  }

  @override
  Widget build(BuildContext context) {
    final greenColor = Colors.green.shade700;

    return Scaffold(
      appBar: AppBar(
        title: Text('srankbazaar_adset'.tr),
        backgroundColor: greenColor,
        elevation: 2,
      ),
      body: FutureBuilder<void>(
        future: _adsetPriceFuture,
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
                                  'package_details'.tr,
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
                                        ? "view_less".tr
                                        : "view_more".tr,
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
                                  'upload_adset'.tr,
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
                                    provider.data
                                        ? "view_less".tr
                                        : "view_more".tr,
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
                                  'advertisement_setup'.tr,
                                  style: TextStyle(
                                    color: greenColor,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                Text(
                                  'excited_to_showcase'.tr,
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
              buttonText: "upload_new_adset".tr,
              buttonIcon: FontAwesomeIcons.briefcase.data,
              description: "personal_business_promotion".tr,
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
              buttonText: "view_adset_history".tr,
              // ignore: deprecated_member_use
              buttonIcon: FontAwesomeIcons.cogs.data,
              description: "previous_adset_history".tr,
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
            'want_to_upload_adset'.tr,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'post_ad_local_area'.tr,
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 24),

          /// Key Advantages
          Text(
            'key_advantages'.tr,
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
                  text: 'adsets_advantages'.tr,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'budget_control'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'budget_control_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'ad_creative_testing'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'ad_creative_testing_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'placement_optimization'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'placement_optimization_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'targeted_audience'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'targeted_audience_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'scheduling'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'scheduling_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'objective_alignment'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'objective_alignment_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'performance_monitoring'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'performance_monitoring_desc'.tr,
                ),
                TextSpan(
                  text: '\n\n✔ ',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(
                  text: 'flexibility'.tr,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: greenColor),
                ),
                TextSpan(text: 'flexibility_desc'.tr),
              ],
            ),
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 25),

          /// More Business Info Section
          Text(
            'enhanced_business_info'.tr,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'enhanced_business_info_desc'.tr,
            style: TextStyle(fontSize: 17, color: Colors.black87, height: 1.4),
          ),
          const SizedBox(height: 24),
          Text(
            'more_key_benefits'.tr,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          ...[
            'benefit1'.tr,
            'benefit2'.tr,
            'benefit3'.tr,
            'benefit4'.tr,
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
            'customer_reviews_feedback'.tr,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: greenColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'customer_reviews_feedback_desc'.tr,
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
            title: "adset_banner_top".tr,
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 1 jpg.jpg',
            size: "adset_banner_top_size".tr,
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Top Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Top Banner"),
            color: Colors.green,
          ),
          adSetPriceCard(
            context: context,
            title: "adset_banner_middle".tr,
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset poster 1 psd 07-10-23 jpg.jpg',
            size: "adset_banner_middle_size".tr,
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Middle Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Middle Banner"),
            color: Colors.teal,
          ),
          adSetPriceCard(
            context: context,
            title: "adset_banner_bottom".tr,
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 2 jpg.jpg',
            size: "adset_banner_bottom_size".tr,
            oneMonthPrice:
                provider.getPrice('1 Month', "For Dashboard", "Bottom Banner"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Dashboard", "Bottom Banner"),
            color: Colors.deepOrange,
          ),
          adSetPriceCard(
            context: context,
            title: "business_category".tr,
            imagePath:
                'assets/images/AdsetBanner/srankbazaar adset banner 1 jpg.jpg',
            size: "adset_banner_bottom_size".tr,
            oneMonthPrice:
                provider.getPrice('1 Month', "For Category", "Category"),
            threeMonthPrice:
                provider.getPrice('3 Months', "For Category", "Category"),
            color: Colors.indigo,
          ),
          const SizedBox(height: 20),
           Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(
                child: Text(
                  "note_gst".tr,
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
                    label: Text("preview".tr),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Center(
                child: Text(
                  'banner_size'.trParams({
                    'size': size,
                  }),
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
                    _priceRow("one_Month".tr, oneMonthPrice!),
                    const SizedBox(height: 8),
                    _priceRow("three_Months".tr, threeMonthPrice!),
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
