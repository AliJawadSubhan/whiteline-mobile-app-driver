// lib/screens/splash_screen.dart
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/auth/application_status_screen.dart';
import 'package:customerapp/screens/auth/profile_setup_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/onboarding/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _lottieController;
  bool _showLottie = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();

    _lottieController = AnimationController(
      duration: const Duration(milliseconds: 3500),
      vsync: this,
    );

    _startAnimationSequence();
  }

  void _startAnimationSequence() async {
    // Wait before showing the Lottie
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    setState(() {
      _showLottie = true;
    });

    // Start the animation
    await _lottieController.forward();

    if (!mounted) return;

    // Check auth status before navigating
    await _checkAndNavigate();
  }

  Future<void> _checkAndNavigate() async {
    if (_isChecking) return;
    _isChecking = true;

    try {
      // Get auth provider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Check auth status
      await authProvider.checkAuthStatus();

      if (!mounted) return;

      final status = authProvider.status;

      // Navigate based on status
      Widget nextScreen;

      switch (status) {
        case AuthStatus.authenticated:
          // User is fully logged in - go to home
          nextScreen = const DriverHomeScreen();
          break;

        case AuthStatus.signupRequired:
          // User has verified OTP but needs to complete signup
          final phone =
              authProvider.phoneNumber ?? authProvider.getSignupPhone();
          nextScreen = ProfileSetupScreen(phoneNumber: phone);
          break;

        case AuthStatus.pendingReview:
          // User has submitted application, waiting for review
          nextScreen = const ApplicationStatusScreen();
          break;

        case AuthStatus.rejected:
          // Application was rejected - show status screen
          nextScreen = const ApplicationStatusScreen();
          break;

        case AuthStatus.approved:
          // Application approved but might need full login
          // Try to get full session
          final hasSession = authProvider.hasValidSession();
          if (hasSession) {
            nextScreen = const DriverHomeScreen();
          } else {
            // Need to login again with OTP
            nextScreen = const LoginScreen();
          }
          break;

        case AuthStatus.unauthenticated:
        default:
          // Check if user has seen onboarding

          final hasSeenOnboarding =
              PrefsManager().getBool('has_seen_onboarding') ?? false;

          if (hasSeenOnboarding) {
            nextScreen = const LoginScreen();
          } else {
            nextScreen = const OnboardingScreen();
          }
          break;
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => nextScreen),
        );
      }
    } catch (e) {
      // Error during check - go to login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } finally {
      _isChecking = false;
    }
  }

  @override
  void dispose() {
    _lottieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Image.asset("assets/images/splash_bg.png"),
          ),
          Center(
            child: _showLottie
                ? ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.black,
                      BlendMode.srcIn,
                    ),
                    child: Lottie.asset(
                      'assets/icons/wl.json',
                      width: 800,
                      height: 800,
                      controller: _lottieController,
                      fit: BoxFit.contain,
                      frameRate: const FrameRate(60),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const Positioned(
            bottom: 35,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "Professional Chauffeur Partner App",
                style: TextStyle(letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
