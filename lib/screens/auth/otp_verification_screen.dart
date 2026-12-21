import 'package:customerapp/core/api/profile_api_service.dart';
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/screens/auth/application_status_screen.dart';
import 'package:customerapp/screens/auth/profile_setup_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final int otpLength;
  final int resendTimeoutSeconds;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.otpLength = 4,
    this.resendTimeoutSeconds = 45,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late List<String> _otpValues;
  int _remainingSeconds = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool _isResendLoading = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.otpLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List.generate(widget.otpLength, (_) => FocusNode());
    _otpValues = List.generate(widget.otpLength, (_) => '');
    _remainingSeconds = widget.resendTimeoutSeconds;
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
        _startTimer();
      }
    });
  }

  void _onOtpChanged(int index, String value) {
    setState(() {
      _errorMessage = null;
      _otpValues[index] = value;
    });

    if (value.isNotEmpty && index < widget.otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    if (_otpValues.every((v) => v.isNotEmpty)) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpValues.any((v) => v.isEmpty)) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final enteredOtp = _otpValues.join();

    final success = await authProvider.verifyOtp(
      mobile: "+966${widget.phoneNumber.replaceAll('-', '')}",
      otpCode: enteredOtp,
      purpose: 'driver_auth',
      fcmToken: PrefsManager().getString(PrefsManager.fcmToken),
    );

    setState(() {
      _isLoading = false;
    });

    if (!success) {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'otp_invalid_code'.tr();
      });
      return;
    }

    final status = authProvider.status;

    // ─── Sync language with server for brand-new drivers ───────────────
    // A brand-new driver picked their language during onboarding BEFORE
    // they had an auth token, so the server hasn't been told yet. Now that
    // verifyOtp has saved the token, push the current locale up.
    try {
      final currentLang = context.locale.languageCode; // 'en' | 'ar'
      final profileApi = ProfileApiService();
      await profileApi.updateLanguage(currentLang);
    } catch (e) {
      debugPrint('Failed to sync preferred language: $e');
    }

    // ───────────────────────────────────────────────────────────────────

    if (!mounted) return;

    if (status == AuthStatus.authenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
      );
    } else if (status == AuthStatus.rejected ||
        status == AuthStatus.pendingReview) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ApplicationStatusScreen()),
      );
    } else if (status == AuthStatus.signupRequired) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(phoneNumber: widget.phoneNumber),
        ),
      );
    }
  }

  Future<void> _resendOtp() async {
    if (_remainingSeconds > 0) return;

    setState(() => _isResendLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isResendLoading = false;
      _remainingSeconds = widget.resendTimeoutSeconds;
      _errorMessage = null;
      for (int i = 0; i < widget.otpLength; i++) {
        _controllers[i].clear();
        _otpValues[i] = '';
      }
      _focusNodes[0].requestFocus();
    });
    _startTimer();
  }

  String get _formattedPhoneNumber => widget.phoneNumber;

  KeyEventResult _handleOtpKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
        _controllers[index - 1].clear();
        _otpValues[index - 1] = '';
        setState(() {
          _errorMessage = null;
        });
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),

                      Image.asset("assets/images/otp-cover.png"),
                      const SizedBox(height: 18),

                      Text(
                        'otp_verification_title'.tr(),
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              color: const Color(0xff3F3F3F),
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 12),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'otp_enter_code_sent_to'.tr(),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontSize: 14,
                                  color: AppTheme.greyStart,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Directionality(
                                textDirection: ui.TextDirection.ltr,
                                child: Text(
                                  "+966-${_formattedPhoneNumber}",
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: AppTheme.greyStart,
                                        fontFamily: "InterNew",
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '(${'edit'.tr()})',
                                  style: TextStyle(
                                    color: Colors.blue.shade600,
                                    fontSize: 14,
                                    fontFamily: "InterNew",
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(widget.otpLength, (index) {
                            final bool hasError = _errorMessage != null;
                            final bool isSuccess = _successMessage != null;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: SizedBox(
                                width: 50,
                                height: 60,
                                child: Focus(
                                  onKeyEvent: (node, event) =>
                                      _handleOtpKeyEvent(index, event),
                                  child: TextField(
                                    controller: _controllers[index],
                                    focusNode: _focusNodes[index],
                                    textAlign: TextAlign.center,
                                    textAlignVertical: TextAlignVertical.center,
                                    keyboardType: TextInputType.number,
                                    maxLength: 1,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (value) =>
                                        _onOtpChanged(index, value),
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 0,
                                            vertical: 18,
                                          ),
                                      counterText: '',
                                      filled: true,
                                      fillColor: AppTheme.white,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: hasError
                                              ? AppTheme.red
                                              : isSuccess
                                              ? AppTheme.primary
                                              : AppTheme.greyStart.withOpacity(
                                                  0.4,
                                                ),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: hasError
                                              ? AppTheme.red
                                              : AppTheme.primary,
                                          width: hasError || isSuccess ? 1 : 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'otp_didnt_get_code'.tr(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.greyStart,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (_remainingSeconds > 0)
                                  Text(
                                    '${'otp_resend_in'.tr()}${_remainingSeconds.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.greyStart,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _isResendLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.primary,
                                    ),
                                  )
                                : TextButton(
                                    onPressed: _remainingSeconds == 0
                                        ? _resendOtp
                                        : null,
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'resend_otp'.tr(),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: _remainingSeconds == 0
                                            ? AppTheme.primaryDark
                                            : AppTheme.primaryDark.withOpacity(
                                                0.7,
                                              ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              if (_errorMessage != null)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, color: AppTheme.red, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppTheme.red,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_successMessage != null)
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _successMessage!,
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              AppButton(
                text: 'verify_and_continue'.tr(),
                isLoading: _isLoading,
                onPressed: _otpValues.every((v) => v.isNotEmpty)
                    ? _verifyOtp
                    : null,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
