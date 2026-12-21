import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('contact_us'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 22),
              Text(
                'here_to_help'.tr(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'concierge_247_note'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: AppTheme.greyStart.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 28),
              _buildContactList(context),
              const SizedBox(height: 24),
              _buildWorkingHoursCard(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactList(BuildContext context) {
    return Column(
      children: [
        _buildContactItem(
          context,
          iconAsset: "assets/icons/support.png",
          label: 'call_support'.tr(),
          value: '+966583117770',
          copyValue: '+966583117770',
          message: 'phone_number_copied'.tr(),
        ),
        _buildContactItem(
          context,
          iconAsset: "assets/icons/whatsapp.png",
          label: 'chat_on_whatsapp'.tr(),
          value: '+966550735956',
          copyValue: '+966550735956',
          message: 'whatsapp_number_copied'.tr(),
        ),
        const SizedBox(height: 4),
        _buildContactItem(
          context,
          icon: Icons.email_outlined,
          label: 'email_us'.tr(),
          value: 'info@whitelineglobal.com',
          copyValue: 'info@whitelineglobal.com',
          message: 'email_copied'.tr(),
        ),
        _buildContactItem(
          context,
          icon: Icons.location_on_outlined,
          label: 'address'.tr(),
          value: 'Building No 7630, Al Muruj Dist, Riyadh',
          copyValue: 'Building No 7630, Al Muruj Dist, Riyadh',
          message: 'address_copied'.tr(),
        ),
      ],
    );
  }

  Widget _buildContactItem(
    BuildContext context, {
    IconData? icon,
    String? iconAsset,
    required String label,
    required String value,
    required String copyValue,
    required String message,
  }) {
    return GestureDetector(
      onTap: () => _copyToClipboard(context, copyValue, message),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            icon != null
                ? SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(icon, size: 18, color: AppTheme.greyStart),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Image.asset(
                      iconAsset!,
                      width: 16,
                      color: AppTheme.greyStart,
                    ),
                  ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: AppTheme.greyEnd),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.black,
                      height: 1.4,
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

  Widget _buildWorkingHoursCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: 12,
            top: 0,
            bottom: 0,
            child: Image.asset('assets/images/logo.png', color: Colors.white),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.access_time,
                          size: 18,
                          color: AppTheme.greyStart,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'working_hours'.tr(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildHoursRow(
                  title: 'concierge_desk'.tr(),
                  hours: 'available_247'.tr(),
                ),
                const SizedBox(height: 6),
                _buildHoursRow(
                  title: 'administrative_office'.tr(),
                  hours: 'admin_office_hours'.tr(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoursRow({required String title, required String hours}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            hours,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
