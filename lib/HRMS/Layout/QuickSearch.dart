import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

Widget jobFeatureCardRow() {
  return SizedBox(
    height: 160,
    child: Row(
      children: [
        // Job for You
        Expanded(
          child: _jobFeatureCard(
            color: Colors.blue.shade50,
            icon: FontAwesomeIcons.suitcase.data,
            iconColor: Colors.blueAccent,
            title: 'job_for_you'.tr,
            subtitle: 'top_picks_for_you'.tr,
          ),
        ),

        // Nearby Jobs
        Expanded(
          child: _jobFeatureCard(
            color: Colors.green.shade50,
            icon: FontAwesomeIcons.locationDot.data,
            iconColor: Colors.green,
            title: 'nearby_jobs'.tr,
            subtitle: 'around_your_area'.tr,
          ),
        ),

        // High Packages
        Expanded(
          child: _jobFeatureCard(
            color: Colors.orange.shade50,
            icon: FontAwesomeIcons.moneyBillTrendUp.data,
            iconColor: Colors.blue,
            title: 'well_paying'.tr,
            subtitle: 'top_salary_offers'.tr,
          ),
        ),
      ],
    ),
  );
}

Widget _jobFeatureCard({
  required Color color,
  required IconData icon,
  required Color iconColor,
  required String title,
  required String subtitle,
}) {
  return Card(
    elevation: 3,
    margin: const EdgeInsets.all(6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    color: Colors.white,
    child: SizedBox.expand(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: iconColor),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
