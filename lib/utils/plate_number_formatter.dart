import 'package:flutter/services.dart';

class PlateNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Strip everything except letters and digits, uppercase it
    final raw = newValue.text
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();

    // Max 7 alphanumeric characters (4 digits + 3 letters, or 3 letters + 4 digits)
    final trimmed = raw.length > 7 ? raw.substring(0, 7) : raw;

    // Decide layout based on first character:
    // - starts with digit  -> DDDD-LLL (e.g. 7435-RUA)
    // - starts with letter -> LLL-DDDD (e.g. RUA-7435)
    final String formatted;
    if (trimmed.isEmpty) {
      formatted = '';
    } else if (RegExp(r'^[0-9]').hasMatch(trimmed)) {
      // digits first
      final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
      final letters = trimmed.replaceAll(RegExp(r'[^A-Z]'), '');
      final d = digits.length > 4 ? digits.substring(0, 4) : digits;
      final l = letters.length > 3 ? letters.substring(0, 3) : letters;
      formatted = l.isEmpty ? d : '$d-$l';
    } else {
      // letters first
      final letters = trimmed.replaceAll(RegExp(r'[^A-Z]'), '');
      final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
      final l = letters.length > 3 ? letters.substring(0, 3) : letters;
      final d = digits.length > 4 ? digits.substring(0, 4) : digits;
      formatted = d.isEmpty ? l : '$l-$d';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Saudi plate number validator.
///
/// Accepts both layouts produced by [PlateNumberFormatter]:
///   - DDDD-LLL  (e.g. "7435-RUA")
///   - LLL-DDDD  (e.g. "RUA-7435")
///
/// Also accepts input without the dash (e.g. "7435RUA", "RUA7435").
class PlateNumberValidator {
  /// Returns `null` if valid, otherwise an i18n key (call `.tr()` at the call site).
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'error_plate_number_invalid';
    }

    final input = value.trim().toUpperCase();

    final match = RegExp(
      r'^(?:(\d{4})[-\s]?([A-Z]{3})|([A-Z]{3})[-\s]?(\d{4}))$',
    ).firstMatch(input);

    if (match == null) {
      return 'error_plate_number_invalid';
    }

    return null;
  }

  /// Returns the canonical "DDDD-LLL" form, or `null` if malformed.
  static String? normalize(String? value) {
    if (value == null) return null;
    final input = value.trim().toUpperCase();
    final match = RegExp(
      r'^(?:(\d{4})[-\s]?([A-Z]{3})|([A-Z]{3})[-\s]?(\d{4}))$',
    ).firstMatch(input);
    if (match == null) return null;
    final digits = match.group(1) ?? match.group(4)!;
    final letters = match.group(2) ?? match.group(3)!;
    return '$digits-$letters';
  }

  /// True if the field holds a complete, valid plate.
  static bool isComplete(String? value) => validate(value) == null;
}
