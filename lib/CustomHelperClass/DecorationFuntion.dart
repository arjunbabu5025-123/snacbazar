import 'package:flutter/material.dart';

import '../Constant/ConstantColor.dart';

final linearGradient = LinearGradient(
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

final cardDecoration = BoxDecoration(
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

final servicesDecoration = BoxDecoration(
  borderRadius: BorderRadius.circular(10),
  // border: Border.all(
  //   width: 0.8,
  //   color: Colors.black26,
  // ),
  color: Colors.white.withOpacity(0.85), // not too transparent
);

TextStyle getTextHead1(ThemeData theme) {
  return theme.textTheme.titleLarge!.copyWith(
    fontWeight: FontWeight.w800,
    color: Colors.black,
  );
}

TextStyle? getTextHead2(ThemeData theme) {
  return theme.textTheme.titleLarge
      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 17);
}
