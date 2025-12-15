import 'package:flutter/material.dart';
import '../Constant/ConstantColor.dart';

/// =======================
/// 🌈 BACKGROUND GRADIENTS
/// =======================

final LinearGradient appMainVerticalGradient = LinearGradient(
  colors: [
    CustomColor.hometopBars,
    CustomColor.topBars,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
    Colors.white,
  ],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

/// =======================
/// 📦 CARD DECORATIONS
/// =======================

final BoxDecoration primaryCardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(14),
  boxShadow: [
    BoxShadow(
      blurRadius: 12,
      offset: const Offset(0, 4),
      color: Colors.black.withOpacity(0.04),
    ),
  ],
);

/// Light service card / chip style
final BoxDecoration serviceItemDecoration = BoxDecoration(
  color: Colors.white.withOpacity(0.85),
  borderRadius: BorderRadius.circular(10),
);

/// =======================
/// ✍️ TEXT STYLES
/// =======================

/// Big bold section title
TextStyle sectionTitleText(ThemeData theme) {
  return theme.textTheme.titleLarge!.copyWith(
    fontWeight: FontWeight.w800,
    color: Colors.black,
  );
}

/// Medium header text
TextStyle? subSectionTitleText(ThemeData theme) {
  return theme.textTheme.titleLarge?.copyWith(
    fontWeight: FontWeight.w600,
    fontSize: 17,
  );
}


