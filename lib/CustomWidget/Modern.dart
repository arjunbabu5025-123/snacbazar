import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../Constant/ConstantColor.dart';

class ModernButton extends StatelessWidget {
  final String text;
  final Color? color;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool isLoading;

  const ModernButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? CustomColor.jobtopBars;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        shadowColor: Colors.black.withOpacity(0.2),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      icon: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : icon != null
              ? Icon(icon, size: 20)
              : const SizedBox(width: 0),
      label: Text(isLoading ? 'please_wait'.tr : text),
      onPressed: isLoading ? null : onPressed,
    );
  }
}

Widget modernCloseIcon({VoidCallback? onTap}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(30),
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.close,
        size: 20,
        color: Colors.black87,
      ),
    ),
  );
}

Widget editButton({
  required IconData iconData,
  required VoidCallback onTap,
  String label = 'edit', // default edit
}) {
  return TextButton.icon(
    onPressed: onTap,
    icon: Icon(
      iconData,
      color: CustomColor.jobtopBars,
      size: 20,
    ),
    label: Text(
      label.tr,
      style: TextStyle(
        color: CustomColor.jobtopBars,
        fontSize: 16,
      ),
    ),
  );
}

Widget modernConatiner({required Widget widget}) {
  return Container(
    padding: const EdgeInsets.all(4),
    margin: const EdgeInsets.symmetric(horizontal: 2),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: widget,
  );
}

Widget buildActionButton({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
  Color? color,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.green.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
