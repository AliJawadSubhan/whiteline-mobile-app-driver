import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/core/providers/earnings_provider.dart';
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/providers/profile_provider.dart';
import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LogoutBottomSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _LogoutConfirmationSheet(),
    );
  }
}

class _LogoutConfirmationSheet extends StatefulWidget {
  const _LogoutConfirmationSheet();

  @override
  State<_LogoutConfirmationSheet> createState() =>
      _LogoutConfirmationSheetState();
}

class _LogoutConfirmationSheetState extends State<_LogoutConfirmationSheet> {
  bool _isLoggingOut = false;

  Future<void> _handleLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    final auth = context.read<AuthProvider>();

    try {
      await auth.logout();

      if (!mounted) return;
      context.read<DashboardProvider>().reset();
      context.read<ProfileProvider>().reset();
      context.read<RidesProvider>().reset();
      context.read<EarningsProvider>().reset();
      context.read<NotificationsProvider>().reset();

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF868787).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(18.0),
              decoration: const BoxDecoration(
                color: Color(0xFFF7EEEB),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                "assets/icons/logout.png",
                color: const Color(0xFFE74C3C),
                width: 28,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'confirm_logout'.tr(),
              style: const TextStyle(
                color: Color(0xFF20272A),
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'logout_confirm_desc_newline'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF868787),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            AppButton(
              text: 'yes_logout'.tr(),
              isLoading: _isLoggingOut,
              onPressed: _isLoggingOut ? null : _handleLogout,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isLoggingOut
                    ? null
                    : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'cancel'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
