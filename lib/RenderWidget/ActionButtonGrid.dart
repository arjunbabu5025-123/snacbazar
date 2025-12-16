import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

class _ActionButtonItem {
  final IconData icon;
  final String label;
  final String path;

  const _ActionButtonItem({
    required this.icon,
    required this.label,
    required this.path,
  });
}

class ActionButtonsGrid extends StatelessWidget {
  final void Function(String path) onPresses;

  ActionButtonsGrid({
    Key? key,
    required this.onPresses,
  }) : super(key: key);

  final List<_ActionButtonItem> actionItems = [
    _ActionButtonItem(icon: Icons.call, label: 'callNow'.tr, path: '/callnow'),
    _ActionButtonItem(icon: Icons.info, label: 'enquiry'.tr, path: '/enquiry'),
    _ActionButtonItem(icon: Icons.web, label: 'website'.tr, path: '/website'),
    _ActionButtonItem(
        icon: FontAwesomeIcons.whatsapp, label: 'whatApp'.tr, path: '/whatApp'),
    _ActionButtonItem(
        icon: Icons.navigation_outlined,
        label: 'navigate'.tr,
        path: '/navigate'),
    _ActionButtonItem(
        icon: Icons.arrow_circle_down, label: 'Brochure'.tr, path: '/download'),
    _ActionButtonItem(
        icon: Icons.business, label: 'businessCard'.tr, path: '/business-card'),
    _ActionButtonItem(icon: Icons.share, label: 'share'.tr, path: '/share'),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      itemCount: actionItems.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 10.0,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) {
        return _buildGridButton(actionItems[index]);
      },
    );
  }

  Widget _buildGridButton(_ActionButtonItem item) {
    return GestureDetector(
      onTap: () => onPresses(item.path), // Use path for routing/navigation
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: Colors.green, size: 30),
            const SizedBox(height: 8),
            Text(
              item.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
