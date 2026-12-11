import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';

PreferredSizeWidget buildChatAppBar({
  required BuildContext context,
  required String userName,
  VoidCallback? onBack,
  VoidCallback? onOptions,
  Widget? trailingIcon,
}) {
  return AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: Colors.white,
    elevation: 0,
    flexibleSpace: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    ),
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
      onPressed: onBack ?? () => Navigator.pop(context),
    ),
    titleSpacing: 0,
    title: Row(
      children: [
        const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFFE9ECEF),
          child: Icon(Icons.person, color: Colors.grey, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SranKText(
                TxtName: userName,
                textlength: 25,
                Txtsize: 16,
                Txtfontweight: FontWeight.bold,
              ),
              Text(
                'View business details', // Hardcoded as it's missing in translation files
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        )
      ],
    ),
    actions: const [
      SizedBox(width: 8),
    ],
  );
}
