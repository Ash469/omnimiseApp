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
    final regEx = RegExp(r'^\d*\.?\d*$');
    if (newValue.text.isEmpty || regEx.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}

class LowercaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}

class SlugFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Convert to lowercase and replace spaces with hyphens
    String text = newValue.text.toLowerCase();
    text = text.replaceAll(RegExp(r'[^a-z0-9\-]'), '-');
    text = text.replaceAll(RegExp(r'-+'), '-'); // Remove consecutive hyphens

    // Remove leading/trailing hyphens
    if (text.startsWith('-')) {
      text = text.substring(1);
    }
    if (text.endsWith('-') && text.length > 1) {
      text = text.substring(0, text.length - 1);
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Only allow digits, spaces, hyphens, parentheses, and plus sign
    final regEx = RegExp(r'^[0-9\s\-\(\)\+]*$');
    if (newValue.text.isEmpty || regEx.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}

class WebsiteFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    String text = newValue.text.trim();

    // If user starts typing and hasn't added protocol, don't auto-add yet
    // This allows them to type naturally
    if (text.isEmpty ||
        text.startsWith('http://') ||
        text.startsWith('https://')) {
      return newValue;
    }

    // Only auto-format when they're done typing (not while typing)
    return newValue;
  }
}

// Custom formatter template for your own use
class CustomFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Add your formatting logic here
    return newValue;
  }
}