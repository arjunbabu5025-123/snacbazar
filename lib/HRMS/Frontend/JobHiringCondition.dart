import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

class SupportPolicyCard extends StatelessWidget {
  const SupportPolicyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Heading
          Row(
            children: [
              Icon(FontAwesomeIcons.lifeRing.data, color: Colors.grey),
              SizedBox(width: 10),
              Text(
                'support_and_policy'.tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Option List
          Column(
            children: [
              _buildLinkTile(
                context,
                icon: FontAwesomeIcons.questionCircle.data,
                title: "help_and_support".tr,
                url: "https://srankbazaar.com/support",
              ),
              _buildLinkTile(
                context,
                icon: FontAwesomeIcons.shieldAlt.data,
                title: "privacy_policy".tr,
                url: "https://srankbazaar.com/jobprivacypolicy?hide=true",
              ),
              _buildLinkTile(
                context,
                icon: FontAwesomeIcons.fileContract.data,
                title: "terms_and_conditions".tr,
                url: "https://srankbazaar.com/jobtermandcondition?hide=true",
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLinkTile(BuildContext context,
      {required IconData icon, required String title, required String url}) {
    return InkWell(
      onTap: () {
        if (title == 'Help and Support') {
          Get.toNamed('/supportCenter');
        } else if (title == 'Privacy Policy') {
          Get.toNamed('/policy', arguments: {
            '/url': "https://srankbazaar.com/jobprivacypolicy?hide=true"
          });
        } else {
          Get.toNamed('/policy', arguments: {
            '/url': "https://srankbazaar.com/jobtermandcondition?hide=true"
          });
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
