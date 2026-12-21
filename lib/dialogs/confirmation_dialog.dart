// lib/widgets/confirm_action_dialog.dart
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ConfirmActionDialog {
  ConfirmActionDialog._();

  /// Shows a two-button confirmation dialog matching the app's design.
  ///
  /// Returns `true` if the user tapped the confirm button, `false` or `null`
  /// otherwise (dismissed or tapped cancel).
  ///
  /// [cancelText] and [confirmText] default to the localized "Cancel" /
  /// "Confirm" strings when `null` is passed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String? cancelText,
    String? confirmText,

    /// Optional override for the confirm button's background.
    /// Defaults to [AppTheme.primary] (the same green you use elsewhere).
    Color? confirmColor,

    /// Optional override for the confirm button's text color.
    Color? confirmTextColor,
    IconData? icon,
  }) async {
    final resolvedCancelText = cancelText ?? 'cancel'.tr();
    final resolvedConfirmText = confirmText ?? 'confirm'.tr();

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 32,
                color: confirmColor ?? AppTheme.primaryDarkText,
              ),
              const SizedBox(height: 10),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: 'InterNew',
              ),
            ),
          ],
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: AppTheme.black,
            height: 1.4,
            fontFamily: 'InterNew',
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.black, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: Colors.black87,
                  ),
                  child: FittedBox(
                    child: Text(
                      resolvedCancelText,
                      style: const TextStyle(
                        fontFamily: 'InterNew',
                        color: AppTheme.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: confirmColor ?? AppTheme.primary,
                    foregroundColor: confirmTextColor ?? AppTheme.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: FittedBox(
                    child: Text(
                      resolvedConfirmText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'InterNew',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return result ?? false;
  }
}
