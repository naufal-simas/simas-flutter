import 'package:flutter/services.dart';

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatPhoneNumberWithStrip(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String formatPhoneNumberWithStrip(String phoneNumber) {
  final digitsOnly = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  final limitedDigits = digitsOnly.length > 12
        ? digitsOnly.substring(0, 12)
        : digitsOnly;
 
    final buffer = StringBuffer();
    for (var i = 0; i < limitedDigits.length; i++) {
      buffer.write(limitedDigits[i]);
      final isLastChar = i == limitedDigits.length - 1;
      final isAfterFirstGroup = i == 2; // setelah 3 digit
      final isAfterSecondGroup = i == 6; // setelah 4 digit berikutnya
      if (!isLastChar && (isAfterFirstGroup || isAfterSecondGroup)) {
        buffer.write('-');
      }
    }
 
    return buffer.toString();
}

String formatPhoneNumber(String phone) {
  if (phone.startsWith('0')) {
    return '62${phone.substring(1)}';
  }

  return phone;
}

final indonesiaPhoneNumberRegex = RegExp(r'^8[1-9][0-9]{7,11}$');

final indonesiaPhoneNumberRegexV2 = RegExp(r'^(?:0|62)8[1-9][0-9]{7,11}$');
