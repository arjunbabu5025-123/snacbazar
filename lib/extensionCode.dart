import 'package:flutter/material.dart';

extension TappableWidget on Widget {
  Widget onTap(VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: this,
    );
  }
}

extension StringCasingExtension on String {
  String capitalizeWords() {
    return split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
