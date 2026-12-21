import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SupportBottomSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _SupportSheetContent(),
    );
  }
}

class _SupportSheetContent extends StatelessWidget {
  const _SupportSheetContent();

  void _onCallSupport() {
    // TODO: url_launcher tel:+966563117770
  }

  void _onWhatsApp() {
    // TODO: url_launcher https://wa.me/966550735956
  }

  void _onEmail() {
    // TODO: url_launcher mailto:info@whitelineglobal.com
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(24),
          topEnd: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 80,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.grey.shade700,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 28),

              // Headset icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primaryDisable.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Image.asset(
                    "assets/icons/support.png",
                    color: AppTheme.primaryDarkText,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'support_title'.tr(),
                style: const TextStyle(
                  color: AppTheme.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35.0),
                child: Text(
                  'support_subtitle'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.greyStart,
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Contact grid
              Row(
                children: [
                  Expanded(
                    child: _buildContactItem(
                      iconAsset: "assets/icons/support.png",
                      label: 'call_support'.tr(),
                      value: '+966563117770',
                      onTap: _onCallSupport,
                    ),
                  ),
                  Expanded(
                    child: _buildContactItem(
                      iconAsset: "assets/icons/whatsapp.png",
                      label: 'chat_on_whatsapp'.tr(),
                      value: '+966550735956',
                      onTap: _onWhatsApp,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildContactItem(
                      icon: Icons.email_outlined,
                      label: 'email_us'.tr(),
                      value: 'info@whitelineglobal.com',
                      onTap: _onEmail,
                      isEmail: true,
                    ),
                  ),
                  Expanded(
                    child: _buildContactItem(
                      icon: Icons.location_on_outlined,
                      label: 'administrative_office'.tr(),
                      value: 'admin_office_hours'.tr(),
                      onTap: null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Close button
              AppButton(
                text: 'close'.tr(),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactItem({
    IconData? icon,
    String? iconAsset,
    required String label,
    required String value,
    required VoidCallback? onTap,
    bool isEmail = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            icon != null
                ? SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      icon,
                      size: 18,
                      color: AppTheme.primaryDarkText,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Image.asset(
                      iconAsset!,
                      width: 16,
                      color: AppTheme.primaryDarkText,
                    ),
                  ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.greyDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: AppTheme.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      decoration: isEmail ? TextDecoration.underline : null,
                      decorationColor: AppTheme.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
