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

class WordLimitFormatter extends TextInputFormatter {
  final int maxWords;

  WordLimitFormatter(this.maxWords);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Split by whitespace to count words
    // We use trim() to avoid counting leading/trailing empty strings as words initially
    // but we need to be careful not to prevent typing spaces.

    final newText = newValue.text;
    final words = newText.trim().split(RegExp(r'\s+'));

    // If the text ends with whitespace, the split might not capture the "next" word yet,
    // which is fine. But if we have hit the limit, we shouldn't allow starting a new word.

    // Check if we are essentially adding a NEW word that would exceed limit
    int wordCount = words.length;
    if (newText.trim().isEmpty) wordCount = 0;

    if (wordCount > maxWords) {
      // If we are already over, return old value
      return oldValue;
    }

    // Edge case: If we are exactly AT the limit, and the user types a space,
    // that is technically allowed (it's not a new word yet).
    // But if they type a non-space character AFTER the space, that IS a new word.

    if (wordCount == maxWords) {
      // If the new text ends with a whitespace, it means they might be trying to start the (maxWords + 1)th word.
      // We allow the space itself.
      // But if they type a character that makes the split count go up to maxWords+1, we block it.
      // The simple split check above covers this: if newText has maxWords+1 words, it returns oldValue.
      // However, standard spli on "word " gives ["word"]. split on "word a" gives ["word", "a"].
      // So checking words.length > maxWords is usually sufficient.

      // However, let's look at the scenario:
      // Limit 5. Text: "one two three four five" (5 words).
      // User types space: "one two three four five " (still 5 words by split logic usually).
      // User types 's': "one two three four five s" (6 words). -> Blocked.

      // There is a nuance: split(RegExp(r'\s+')) on "one " gives ["one"].
      // So the simple check likely works, but let's verify if we are just adding spaces effectively.
    }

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
