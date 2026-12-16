import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../CustomFunction.dart';
import '../../../Model/Dynamic/BusinessProfile.dart';
import '../../../RenderWidget/CustomRender.dart';

class BusinessCardScreen extends StatelessWidget {
  BusinessCardScreen({super.key});

  final ScreenshotController screenshotController = ScreenshotController();

  void _launchPhone(String phone) => launchUrl(Uri.parse("tel:$phone"));
  void _launchEmail(String email) => launchUrl(Uri.parse("mailto:$email"));

  Future<void> _sharePoster() async {
    try {
      final Uint8List? imageBytes = await screenshotController.capture();
      if (imageBytes == null) {
        showCustomSnackBar("ohh_no".tr, 'capture_failed'.tr,
            color: Colors.red.shade700);
        return;
      }

      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/poster_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles([XFile(filePath)]);
    } catch (e) {
      debugPrint("Error sharing: $e");
      showCustomSnackBar("ohh_no".tr, 'capture_failed'.tr,
          color: Colors.red.shade700);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final BusinessProfile businessProfile = arguments['businessCard'];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: Text('digitalBusinessCard'.tr),
        backgroundColor: Colors.teal,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sharePoster,
        icon: const Icon(Icons.share),
        label: Text("shareCard".tr),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Screenshot(
          controller: screenshotController,
          child: Card(
            color: const Color(0xFFb6e2d3),
            elevation: 6,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: ResizeImage(
                      NetworkImage(businessProfile.businessImage ?? ''),
                      width: 300,
                    ),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    capitalizeFirstLetter(
                        str: businessProfile.businessName ?? ''),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (businessProfile.tagLine?.isNotEmpty ?? false)
                    Text(
                      businessProfile.tagLine!,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    businessProfile.businessCategoryName ?? '',
                    style: const TextStyle(color: Colors.teal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${businessProfile.fullAddress}, ${businessProfile.pincode}",
                    style: const TextStyle(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.grey.shade300),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _contactButton(
                          Icons.phone,
                          Colors.green,
                          () =>
                              _launchPhone(businessProfile.mobileNumber ?? '')),
                      const SizedBox(width: 20),
                      _contactButton(Icons.email, Colors.red,
                          () => _launchEmail(businessProfile.email ?? '')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionTitle("overview".tr),
                  const SizedBox(height: 10),
                  _infoTile("phone".tr, businessProfile.mobileNumber ?? '',
                      "tel:${businessProfile.mobileNumber}"),
                  _infoTile("email".tr, businessProfile.email ?? '',
                      "mailto:${businessProfile.email}"),
                  _infoTile("website".tr, businessProfile.website ?? '',
                      businessProfile.website ?? ''),
                  const SizedBox(height: 20),
                  _sectionTitle("connectWithUs".tr),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    children: _buildSocialIcons(context, businessProfile),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contactButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: CircleAvatar(
        radius: 25,
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  Widget _infoTile(String title, String value, String url) {
    return GestureDetector(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.teal.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text("$title: ",
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Expanded(
                child: Text(value, style: const TextStyle(color: Colors.teal))),
          ],
        ),
      ),
    );
  }

  Widget _socialIcon(BuildContext context, FaIconData icon, String platform,
      BusinessProfile businessProfile) {
    String? link;
    switch (platform) {
      case 'facebook':
        link = businessProfile.facebookLink;
        break;
      case 'twitter':
        link = businessProfile.twitterLink;
        break;
      case 'linkedin':
        link = businessProfile.linkedinLink;
        break;
      case 'instagram':
        link = businessProfile.instagramLink;
        break;
      case 'whatsapp':
        if (businessProfile.whatsappNumber?.isNotEmpty ?? false) {
          return IconButton(
            icon: const FaIcon(FontAwesomeIcons.whatsapp,
                color: Colors.green, size: 28),
            onPressed: () =>
                UrlHelper.whatsapp(context, businessProfile.whatsappNumber!),
          );
        }
        return const SizedBox();
    }

    if (link != null && link.isNotEmpty && link != 'na') {
      return IconButton(
        icon: FaIcon(icon, size: 28),
        onPressed: () => launchExternalUrl(link!),
      );
    }
    return const SizedBox();
  }

  List<Widget> _buildSocialIcons(
      BuildContext context, BusinessProfile businessProfile) {
    return [
      _socialIcon(
          context, FontAwesomeIcons.facebookF, 'facebook', businessProfile),
      _socialIcon(
          context, FontAwesomeIcons.twitter, 'twitter', businessProfile),
      _socialIcon(
          context, FontAwesomeIcons.linkedinIn, 'linkedin', businessProfile),
      _socialIcon(
          context, FontAwesomeIcons.instagram, 'instagram', businessProfile),
      _socialIcon(
          context, FontAwesomeIcons.whatsapp, 'whatsapp', businessProfile),
    ];
  }
}
