import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/utils/app_navigator.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SessionExpiredDialog {
  SessionExpiredDialog._();

  static bool _isShowing = false;

  /// Show the session-expired dialog from anywhere (even without context).
  /// Safe to call multiple times — it won't stack dialogs.
  static Future<void> show() async {
    if (_isShowing) return;

    final context = AppNavigator.context;
    if (context == null) return;

    _isShowing = true;

    await showDialog(
      context: context,
      barrierDismissible: true,
      useRootNavigator: true,
      barrierColor: Colors.black87,
      builder: (dialogContext) => PopScope(
        canPop: false, // prevent back-button dismiss
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'session_expired_title'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'InterNew',
                  color: AppTheme.black,
                ),
              ),
            ],
          ),
          content: Text(
            'session_expired_message'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.black,
              height: 1.4,
              fontFamily: 'InterNew',
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _isShowing = false;

                  // Navigate to login and wipe the stack
                  AppNavigator.navigator?.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'login_again'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'InterNew',
                  ),
                ),
              ),
            ),
          ],
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        ),
      ),
    );

    _isShowing = false;
  }
}
