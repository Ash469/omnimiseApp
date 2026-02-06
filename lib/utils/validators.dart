class Validators {
  // Name validation - must not be empty
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Organization name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  // Slug/Handle validation - alphanumeric and hyphens only
  static String? validateSlug(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Page handle is required';
    }
    final slugRegex = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
    if (!slugRegex.hasMatch(value.trim())) {
      return 'Only lowercase letters, numbers, and hyphens allowed';
    }
    if (value.trim().length < 3) {
      return 'Handle must be at least 3 characters';
    }
    return null;
  }

  // Website URL validation
  static String? validateWebsite(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Website URL is required';
    }

    String url = value.trim();

    // Auto-add https:// if no protocol specified for validation
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );

    if (!urlRegex.hasMatch(url)) {
      return 'Please enter a valid website URL';
    }
    return null;
  }

  // Tagline validation - optional but has max length
  static String? validateTagline(String? value) {
    if (value != null && value.trim().length > 120) {
      return 'Tagline must be 120 characters or less';
    }
    return null;
  }

  // Description validation - minimum word count
  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Description is required';
    }

    final words = value.trim().split(RegExp(r'\s+'));
    final nonEmptyWords = words.where((word) => word.isNotEmpty).toList();

    if (nonEmptyWords.length < 20) {
      return 'Description must be at least 20 words (currently ${nonEmptyWords.length} words)';
    }

    return null;
  }

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // Phone validation - basic format check
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }

    // Remove spaces, hyphens, parentheses for validation
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

    if (cleaned.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return 'Phone number can only contain digits';
    }

    return null;
  }

  // Location validation
  static String? validateLocation(String? value) {
    if (value != null && value.trim().length > 100) {
      return 'Location must be 100 characters or less';
    }
    return null;
  }

  // Dropdown validation - must select a value
  static String? validateDropdown(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Generic required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // URL validation with optional flag
  static String? validateUrl(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'URL is required' : null;
    }

    String url = value.trim();
    if (!url.startsWith('http://') && !url.startsWith('Http://') && !url.startsWith('Https://') &&!url.startsWith('https://')) {
      url = 'https://$url';
    }

    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );

    if (!urlRegex.hasMatch(url)) {
      return 'Please enter a valid URL (e.g., https://example.com)';
    }
    return null;
  }

  // Minimum length validation
  static String? validateMinLength(String? value, int minLength, String fieldName) {
    if (value != null && value.trim().isNotEmpty && value.trim().length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }

  // Custom field validation template
  static String? validateCustomField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    // Add your custom validation logic here
    return null;
  }
}