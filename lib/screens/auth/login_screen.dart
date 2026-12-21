import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/screens/auth/otp_verification_screen.dart';
import 'package:customerapp/screens/webview_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/saudi_phone_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isTyping = false;
  bool _agreedToTerms = true;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  late final AnimationController _carAnimationController;
  late final Animation<Offset> _carSlideAnimation;
  late final Animation<double> _carFadeAnimation;

  @override
  void initState() {
    super.initState();
    PrefsManager().clearAuthData();
    _carAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _carSlideAnimation =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, -1.5)).animate(
          CurvedAnimation(
            parent: _carAnimationController,
            curve: Curves.easeInOut,
          ),
        );

    _carFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _carAnimationController, curve: Curves.easeInOut),
    );

    _phoneFocusNode.addListener(_onFocusChange);

    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WebViewScreen(
              url: 'https://white-line-next.vercel.app/terms',
              title: 'terms_and_conditions'.tr(),
            ),
          ),
        );
      };

    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WebViewScreen(
              url: 'https://white-line-next.vercel.app/privacy',
              title: 'privacy_policy'.tr(),
            ),
          ),
        );
      };
  }

  void _onFocusChange() {
    if (_phoneFocusNode.hasFocus) {
      if (!_isTyping) {
        _carAnimationController.forward().then((_) {
          if (mounted) setState(() => _isTyping = true);
        });
      }
    } else if (!_phoneFocusNode.hasFocus && _isTyping) {
      if (_phoneController.text.isEmpty) {
        _carAnimationController.reverse();
        setState(() => _isTyping = false);
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    _carAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue =
        _agreedToTerms && _phoneController.text.length >= 11;
    final screenWidth = MediaQuery.of(context).size.width;
    final circleSize = screenWidth * 1.4;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            if (!_isTyping)
              Positioned(
                top: -circleSize / 2,
                left: -((circleSize - screenWidth) / 2),
                right: -((circleSize - screenWidth) / 2),
                child: SlideTransition(
                  position: _carSlideAnimation,
                  child: FadeTransition(
                    opacity: _carFadeAnimation,
                    child: Container(
                      width: circleSize,
                      height: 680,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Image.asset(
                      'assets/images/logo.png',
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'app_name'.tr(),
                      style: const TextStyle(
                        color: AppTheme.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'driver_app_tagline'.tr(),
                      style: const TextStyle(
                        color: AppTheme.primaryDark,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (!_isTyping)
                      SlideTransition(
                        position: _carSlideAnimation,
                        child: FadeTransition(
                          opacity: _carFadeAnimation,
                          child: Center(
                            child: Image.asset(
                              'assets/images/car_top.png',
                              width: 160,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 18),

                    Text(
                      'welcome_chauffeur'.tr(),
                      style: const TextStyle(
                        color: Color(0xff3F3F3F),
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (!_isTyping)
                      Text(
                        'enter_mobile_to_continue'.tr(),
                        style: const TextStyle(
                          color: Color(0xff989898),
                          fontSize: 14,
                        ),
                      ),

                    const SizedBox(height: 20),

                    if (_isTyping) ...[
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text('phone_number'.tr()),
                      ),
                      const SizedBox(height: 10),
                    ],

                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.fillColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: _isTyping
                              ? const Color(0xff909887)
                              : const Color(0xffEBEBEB),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadiusDirectional.only(
                                topStart: Radius.circular(15),
                                bottomStart: Radius.circular(15),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/icons/ksa.png',
                                  width: 20,
                                  height: 14,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '+966',
                                  style: TextStyle(
                                    color: AppTheme.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            color: AppTheme.greyStart.withOpacity(0.2),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _phoneController,
                              focusNode: _phoneFocusNode,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [SaudiPhoneFormatter()],
                              onChanged: (_) => setState(() {}),
                              style: const TextStyle(
                                color: AppTheme.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'enter_phone_number_full'.tr(),
                                hintStyle: TextStyle(
                                  color: AppTheme.greyStart.withOpacity(0.4),
                                  fontSize: 16,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(
                                    color: Colors.transparent,
                                    width: 0,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(
                                    color: Colors.transparent,
                                    width: 0,
                                  ),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _agreedToTerms
                                  ? const Color(0xffF1F1F1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: _agreedToTerms
                                    ? const Color(0xffD9D9D9)
                                    : AppTheme.greyStart.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: _agreedToTerms
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: AppTheme.black,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xff646464),
                                fontSize: 14,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(text: 'login_terms_prefix'.tr()),
                                TextSpan(
                                  text: 'login_terms_link'.tr(),
                                  style: const TextStyle(
                                    color: Color(0xff646464),
                                    fontWeight: FontWeight.w600,
                                    fontFamily: "InterNew",
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _termsRecognizer,
                                ),
                                TextSpan(text: 'login_terms_and'.tr()),
                                TextSpan(
                                  text: 'login_terms_privacy_link'.tr(),
                                  style: const TextStyle(
                                    color: Color(0xff646464),
                                    fontFamily: "InterNew",
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: _privacyRecognizer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: _isTyping ? 120 : 24),

                    AppButton(
                      text: 'continue_btn'.tr(),
                      onPressed: canContinue
                          ? () {
                              final authProvider = Provider.of<AuthProvider>(
                                context,
                                listen: false,
                              );
                              authProvider
                                  .sendOtp(
                                    "+966${_phoneController.text.replaceAll('-', '')}",
                                  )
                                  .then((success) {
                                    if (success) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (builder) =>
                                              OtpVerificationScreen(
                                                phoneNumber:
                                                    _phoneController.text,
                                              ),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            authProvider.errorMessage ??
                                                'error_failed_send_otp'.tr(),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  });
                            }
                          : null,
                    ),

                    SizedBox(height: _isTyping ? 12 : 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
