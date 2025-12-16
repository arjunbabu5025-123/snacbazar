import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Widget jobFeatureCardRow() {
  return SizedBox(
    height: 160,
    child: Row(
      children: [
        // Job for You
        Expanded(
          child: _jobFeatureCard(
            color: Colors.blue.shade50,
            icon: FontAwesomeIcons.suitcase,
            iconColor: Colors.blueAccent,
            title: 'Job for You',
            subtitle: 'Top picks for you',
          ),
        ),

        // Nearby Jobs
        Expanded(
          child: _jobFeatureCard(
            color: Colors.green.shade50,
            icon: FontAwesomeIcons.locationDot,
            iconColor: Colors.green,
            title: 'Nearby Jobs',
            subtitle: 'Around your area',
          ),
        ),

        // High Packages
        Expanded(
          child: _jobFeatureCard(
            color: Colors.orange.shade50,
            icon: FontAwesomeIcons.moneyBillTrendUp,
            iconColor: Colors.blue,
            title: 'Well-paying',
            subtitle: 'Top salary offers',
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
          children: [
            FaIcon(icon, size: 26, color: iconColor),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    ),
  );
}
