import '../Comptech.dart';

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue) {

    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    // If number is longer than 10, take last 10 digits
    if (digits.length > 10) {
      digits = digits.substring(digits.length - 10);
    }

    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
