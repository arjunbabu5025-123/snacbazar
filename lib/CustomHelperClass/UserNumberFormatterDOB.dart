import 'package:flutter/services.dart';

class UserNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Sirf numbers allow
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Max 8 digits (4242-23-24)
    if (digits.length > 8) {
      digits = digits.substring(0, 8);
    }

    String formatted = '';

    for (int i = 0; i < digits.length; i++) {
      formatted += digits[i];

      // Hyphen positions
      if (i == 3 || i == 5) {
        if (i != digits.length - 1) {
          formatted += '-';
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
