import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactLauncher {
  ContactLauncher._();

  /// Opens the device's phone dialer with [phone] pre-filled.
  /// Returns true if the dialer was launched.
  static Future<bool> callPhone(
    BuildContext context, {
    required String phone,
  }) async {
    final sanitized = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (sanitized.isEmpty) {
      _snack(context, 'Phone number not available');
      return false;
    }

    final uri = Uri(scheme: 'tel', path: sanitized);
    return _launch(context, uri, failureMessage: 'Could not open dialer');
  }

  /// Opens WhatsApp chat with the given phone number.
  /// [phone] can include `+`, spaces, or dashes — they are stripped.
  static Future<bool> openWhatsApp(
    BuildContext context, {
    required String phone,
    String? prefilledMessage,
  }) async {
    // wa.me expects digits only, no '+'.
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) {
      _snack(context, 'WhatsApp number not available');
      return false;
    }

    final query = prefilledMessage == null
        ? ''
        : '?text=${Uri.encodeComponent(prefilledMessage)}';
    final uri = Uri.parse('https://wa.me/$digits$query');

    return _launch(context, uri, failureMessage: 'Could not open WhatsApp');
  }

  // ── Internals ─────────────────────────────────────────────────────

  static Future<bool> _launch(
    BuildContext context,
    Uri uri, {
    required String failureMessage,
  }) async {
    try {
      if (!await canLaunchUrl(uri)) {
        _snack(context, failureMessage);
        return false;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    } catch (e) {
      debugPrint('[ContactLauncher] launch failed for $uri: $e');
      _snack(context, failureMessage);
      return false;
    }
  }

  static void _snack(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
