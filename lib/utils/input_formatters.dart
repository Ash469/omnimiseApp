import 'package:flutter/services.dart';

class CapitalizeFirstLetterFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Capitalize first letter of the entire text
    String newText = newValue.text;
    if (newText.isNotEmpty) {
      newText = newText[0].toUpperCase() + newText.substring(1);
    }

    return TextEditingValue(
      text: newText,
      selection: newValue.selection,
    );
  }
}

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Capitalize first letter after spaces
    String text = newValue.text;
    String result = '';
    bool capitalizeNext = true;

    for (int i = 0; i < text.length; i++) {
      if (text[i] == ' ' || text[i] == '\n') {
        result += text[i];
        capitalizeNext = true;
      } else if (capitalizeNext) {
        result += text[i].toUpperCase();
        capitalizeNext = false;
      } else {
        result += text[i];
      }
    }

    return TextEditingValue(
      text: result,
      selection: newValue.selection,
    );
  }
}

class DecimalInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Allow only numbers and one decimal point
    final regEx = RegExp(r'^\d*\.?\d*$');
    if (newValue.text.isEmpty || regEx.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}