import 'package:flutter/services.dart';

class MobileNumberFormatter extends TextInputFormatter {
  static final RegExp _nonDigit = RegExp(r'\D');

  static String format(String value) {
    var digits = value.replaceAll(_nonDigit, '');
    if (digits.length > 10) digits = digits.substring(0, 10);
    if (digits.length <= 5) return digits;
    return '${digits.substring(0, 5)} ${digits.substring(5)}';
  }

  static String digits(String value) => value.replaceAll(_nonDigit, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = format(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
