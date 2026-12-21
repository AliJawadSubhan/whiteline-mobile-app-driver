import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/models/support_info.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/contact_launcher.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final ApiService _api = ApiService();

  String appVersion = '';
  SupportInfo? _support;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    SupportInfo support = SupportInfo.fallback;
    String version = appVersion;

    try {
      final info = await PackageInfo.fromPlatform();
      version = info.version;
    } catch (e) {
      debugPrint('[HelpSupport] version load failed: $e');
    }

    try {
      support = await _api.getSupportInfo();
    } catch (e) {
      debugPrint('[HelpSupport] support API failed, using fallback: $e');
    }

    if (!mounted) return;
    setState(() {
      appVersion = version;
      _support = support;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final support = _support ?? SupportInfo.fallback;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text(
          'help_support'.tr(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppTheme.black,
          ),
        ),
        actions: const [NotificationButton()],
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/help_support.png',
                      height: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 180,
                          decoration: BoxDecoration(
                            color: AppTheme.greenLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.headset_mic_outlined,
                            color: AppTheme.primaryDarkText,
                            size: 64,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'help_need_help_title'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.black,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'help_need_help_subtitle'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey.shade800,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'available_247_upper'.tr(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.black,
                          fontFamily: "InterNew",
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSupportCard(
                      icon: Icons.phone,
                      iconBgColor: const Color(0xffF0F0F0),
                      iconColor: AppTheme.black,
                      title: 'call_support_title'.tr(),
                      phoneNumber: support.supportPhone,
                      buttonText: 'call_now_upper'.tr(),
                      buttonColor: AppTheme.black,
                      buttonTextColor: Colors.white,
                      onPressed: () => ContactLauncher.callPhone(
                        context,
                        phone: support.dialerPhone,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSupportCard(
                      assetIcon: "assets/icons/whatsapp.png",
                      iconBgColor: const Color(0xff25D366).withOpacity(0.1),
                      iconColor: const Color(0xff25D366),
                      title: 'whatsapp_support_title'.tr(),
                      phoneNumber: support.whatsappNumber,
                      buttonText: 'chat_on_whatsapp_upper'.tr(),
                      buttonColor: AppTheme.primary,
                      buttonTextColor: AppTheme.black,
                      onPressed: () => ContactLauncher.openWhatsApp(
                        context,
                        phone: support.whatsappNumber,
                        prefilledMessage:
                            "Hi Whiteline support, I need help with my ride.",
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSupportCard({
    IconData? icon,
    String? assetIcon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String phoneNumber,
    required String buttonText,
    required Color buttonColor,
    required Color buttonTextColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: icon != null
                    ? Icon(icon, color: iconColor, size: 22)
                    : Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Image.asset(assetIcon!, color: iconColor),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: "InterNew",
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phoneNumber,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: "InterNew",
                        color: AppTheme.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: buttonTextColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                buttonText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: "InterNew",
                  color: buttonTextColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
