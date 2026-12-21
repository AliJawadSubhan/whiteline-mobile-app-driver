import 'dart:ui' as ui;

import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String? _selectedLanguage;
  bool showLanguageDialog = true;

  /// Keys + assets only. Translated text resolved in `build()`.
  final List<OnboardingPageData> _pages = const [
    OnboardingPageData(
      image: 'assets/images/ob-1.jpg',
      titleKey: 'onboarding_drive_with_white_line',
      descriptionKey: 'onboarding_drive_description',
    ),
    OnboardingPageData(
      image: 'assets/images/ob-2.jpeg',
      titleKey: 'onboarding_serve_clients',
      descriptionKey: 'onboarding_serve_description',
    ),
    OnboardingPageData(
      image: 'assets/images/ob-3.png',
      titleKey: 'onboarding_earn_more',
      descriptionKey: 'onboarding_earn_description',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void _nextPage() async {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.markOnboardingSeen();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (builder) => const LoginScreen()),
      );
    }
  }

  void _skip() {
    _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _selectLanguage(String code) async {
    setState(() => _selectedLanguage = code);
    await context.setLocale(Locale(code));
    await PrefsManager().setLanguageCode(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return OnboardingPage(data: _pages[index]);
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        color: Colors.white,
                        width: 40,
                        height: 40,
                      ),
                      Text(
                        'app_name'.tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (_currentPage < 2)
                    GestureDetector(
                      onTap: _skip,
                      child: Text(
                        'skip'.tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _currentPage == index ? 24 : 14,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Colors.black
                              : const Color(0xffB3B4AF),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: _currentPage == _pages.length - 1
                        ? 'get_started'.tr()
                        : 'next'.tr(),
                    onPressed: _nextPage,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          if (showLanguageDialog)
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Choose Your Language',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF20272A),
                                    fontSize: 25,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _LanguageOption(
                                  flag: 'assets/icons/usa.png',
                                  language: 'English',
                                  isSelected: _selectedLanguage == 'en',
                                  onTap: () => _selectLanguage('en'),
                                ),
                                const SizedBox(height: 12),
                                _LanguageOption(
                                  flag: 'assets/icons/ksa.png',
                                  language: 'Arabic',
                                  isSelected: _selectedLanguage == 'ar',
                                  onTap: () => _selectLanguage('ar'),
                                ),
                                const SizedBox(height: 24),
                                AppButton(
                                  text: 'CONTINUE',
                                  onPressed: _selectedLanguage == null
                                      ? null
                                      : () {
                                          setState(() {
                                            showLanguageDialog = false;
                                          });
                                        },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(flag, width: 20),
                  const SizedBox(width: 12),
                  Text(
                    language,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const PositionedDirectional(
                end: 10,
                top: 0,
                bottom: 0,
                child: Icon(
                  Icons.check_circle,
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Static data — holds translation keys, not display text.
class OnboardingPageData {
  final String image;
  final String titleKey;
  final String descriptionKey;

  const OnboardingPageData({
    required this.image,
    required this.titleKey,
    required this.descriptionKey,
  });
}

class OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;

  const OnboardingPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          data.image,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          alignment: AlignmentGeometry.xy(
            data.image == "assets/images/ob-1.jpg"
                ? -0.9
                : data.image == "assets/images/ob-2.jpeg"
                ? -0.38
                : 0,
            0,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.1),
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.5),
                Colors.black.withOpacity(0.9),
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Divider(color: Colors.grey.shade800.withOpacity(0.6)),
                  const SizedBox(height: 30),
                  Text(
                    data.titleKey.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 35,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data.descriptionKey.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
