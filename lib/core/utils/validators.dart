import '../constants/app_strings.dart';

/// Form field validators. Return null if valid, or an error string.
class Validators {
  Validators._();

  /// Required field — rejects null and empty.
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName is required.'
          : AppStrings.validationRequired;
    }
    return null;
  }

  /// Standard email validation.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.validationRequired;
    }
    final regex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!regex.hasMatch(value.trim())) {
      return AppStrings.validationEmail;
    }
    return null;
  }

  /// Password — minimum 8 chars, at least one letter and one number.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.validationRequired;
    }
    if (value.length < 8) {
      return AppStrings.validationPasswordMin;
    }
    return null;
  }

  /// Confirms two passwords match.
  static String? Function(String?) confirmPassword(String password) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return AppStrings.validationRequired;
      }
      if (value != password) {
        return AppStrings.validationPasswordMatch;
      }
      return null;
    };
  }

  /// Indian mobile number — 10 digits, optionally prefixed with +91 or 0.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.validationRequired;
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final regex = RegExp(r'^(?:\+91|0)?[6-9]\d{9}$');
    if (!regex.hasMatch(cleaned)) {
      return AppStrings.validationPhone;
    }
    return null;
  }

  /// Full name — at least 2 chars, letters and spaces only.
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.validationRequired;
    }
    if (value.trim().length < 2) {
      return AppStrings.validationName;
    }
    final regex = RegExp(r"^[a-zA-Z\s'-]+$");
    if (!regex.hasMatch(value.trim())) {
      return 'Name can only contain letters, spaces, and hyphens.';
    }
    return null;
  }

  /// Amount — must be a positive number.
  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.validationRequired;
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Please enter a valid positive amount.';
    }
    return null;
  }

  /// Minimum length check.
  static String? Function(String?) minLength(int min, {String? label}) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return AppStrings.validationRequired;
      }
      if (value.trim().length < min) {
        return '${label ?? 'This field'} must be at least $min characters.';
      }
      return null;
    };
  }

  /// Maximum length check.
  static String? Function(String?) maxLength(int max, {String? label}) {
    return (String? value) {
      if (value != null && value.trim().length > max) {
        return '${label ?? 'This field'} cannot exceed $max characters.';
      }
      return null;
    };
  }

  /// Combines multiple validators — returns first error found.
  static String? Function(String?) compose(
    List<String? Function(String?)> validators,
  ) {
    return (String? value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}
