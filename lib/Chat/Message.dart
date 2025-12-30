import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
    elevation: 1,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.black),
      onPressed: onBack ?? () => Navigator.pop(context),
    ),
    title: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.person, color: Colors.white),
        ),
        const SizedBox(width: 8),
        SranKText(
          TxtName: userName,
          textlength: 20,
          Txtsize: 14,
        )
      ],
    ),
    // actions: [
    //   trailingIcon ??
    //       IconButton(
    //         icon: const Icon(FontAwesomeIcons.ellipsisVertical,
    //             size: 18, color: Colors.black),
    //         onPressed: onOptions ?? () {},
    //       ),
    // ],
  );
}
