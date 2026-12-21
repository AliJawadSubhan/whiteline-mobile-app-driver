import 'dart:async';

import 'package:customerapp/bottomsheets/support_bottom_sheet.dart';
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/models/auth/signup_models.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/utils/HelperFunctions.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key});

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen>
    with SingleTickerProviderStateMixin {
  int _currentState = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  Timer? _statusPollingTimer;
  bool _isCheckingStatus = false;

  SignupStatusResponse? _signupStatus;

  /// Image per state index — data only, no translation needed.
  static const List<String> _stateImages = [
    'assets/images/application_status.png',
    'assets/images/application_status_inprogress.png',
    'assets/images/application_status_rejected.png',
    'assets/images/application_status_approved.png',
  ];

  /// Badge colors per state — kept inline since they never change with locale.
  static const List<Color> _badgeBgColors = [
    Color(0xFFFFEDD5), // UNDER REVIEW
    Color(0xFFFFEDD5), // IN PROGRESS
    Color(0xFFFFDCDD), // REJECTED
    Color(0xFFDEFFE6), // PROFILE ACTIVE
  ];

  static const List<Color> _badgeTextColors = [
    Color(0xFFEA580C),
    Color(0xFFEA580C),
    Color(0xFFFF383C),
    Color(0xFF34C759),
  ];

  /// Resolve translated state objects at build time.
  List<ApplicationState> get _states => [
    ApplicationState(
      title: 'application_submitted_title'.tr(),
      image: _stateImages[0],
      subtitle: 'application_submitted_subtitle'.tr(),
      badgeText: 'badge_under_review'.tr(),
      badgeColor: _badgeBgColors[0],
      badgeTextColor: _badgeTextColors[0],
      steps: [
        StepItem(
          name: 'step_document_submitted'.tr(),
          description: 'step_document_submitted_desc'.tr(),
          status: StepStatus.active,
        ),
        StepItem(
          name: 'step_verify_details'.tr(),
          description: 'step_verify_details_desc'.tr(),
          status: StepStatus.pending,
        ),
        StepItem(
          name: 'step_profile_activation'.tr(),
          description: 'step_profile_activation_desc'.tr(),
          status: StepStatus.pending,
        ),
      ],
    ),
    ApplicationState(
      title: 'application_in_progress_title'.tr(),
      image: _stateImages[1],
      subtitle: 'application_in_progress_subtitle'.tr(),
      badgeText: 'badge_in_progress'.tr(),
      badgeColor: _badgeBgColors[1],
      badgeTextColor: _badgeTextColors[1],
      steps: [
        StepItem(
          name: 'step_document_submitted'.tr(),
          description: 'step_document_submitted_desc'.tr(),
          status: StepStatus.completed,
        ),
        StepItem(
          name: 'step_verify_details'.tr(),
          description: 'step_verify_details_desc'.tr(),
          status: StepStatus.active,
        ),
        StepItem(
          name: 'step_profile_activation'.tr(),
          description: 'step_profile_activation_desc'.tr(),
          status: StepStatus.pending,
        ),
      ],
    ),
    ApplicationState(
      title: 'application_rejected_title'.tr(),
      image: _stateImages[2],
      subtitle: 'application_rejected_subtitle'.tr(),
      badgeText: 'badge_rejected'.tr(),
      badgeColor: _badgeBgColors[2],
      badgeTextColor: _badgeTextColors[2],
      steps: [
        StepItem(
          name: 'step_document_submitted'.tr(),
          description: 'step_document_submitted_desc'.tr(),
          status: StepStatus.completed,
        ),
        StepItem(
          name: 'step_review_pending'.tr(),
          description: 'step_review_pending_desc'.tr(),
          status: StepStatus.rejected,
        ),
        StepItem(
          name: 'step_profile_activation'.tr(),
          description: 'step_profile_activation_desc'.tr(),
          status: StepStatus.pending,
        ),
      ],
    ),
    ApplicationState(
      title: 'application_approved_title'.tr(),
      subtitle: 'application_approved_subtitle'.tr(),
      image: _stateImages[3],
      badgeText: 'badge_profile_active'.tr(),
      badgeColor: _badgeBgColors[3],
      badgeTextColor: _badgeTextColors[3],
      steps: [
        StepItem(
          name: 'step_document_submitted'.tr(),
          description: 'step_document_submitted_desc'.tr(),
          status: StepStatus.completed,
        ),
        StepItem(
          name: 'step_verify_details'.tr(),
          description: 'step_verify_details_desc'.tr(),
          status: StepStatus.completed,
        ),
        StepItem(
          name: 'step_profile_activation'.tr(),
          description: 'step_profile_activation_desc'.tr(),
          status: StepStatus.completed,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _checkStatus();

    _statusPollingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _checkStatus(),
    );
  }

  Future<void> _checkStatus() async {
    if (_isCheckingStatus) return;
    _isCheckingStatus = true;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.checkSignupStatus();

      if (!mounted) return;

      final status = authProvider.status;
      final signupStatus = authProvider.signupStatus;

      setState(() {
        _signupStatus = signupStatus;

        if (status == AuthStatus.approved) {
          _currentState = 3;
        } else if (status == AuthStatus.rejected) {
          _currentState = 2;
        } else if (status == AuthStatus.pendingReview) {
          // stay
        }
      });
    } catch (e) {
      debugPrint('Status check failed: $e');
    } finally {
      _isCheckingStatus = false;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _statusPollingTimer?.cancel();
    super.dispose();
  }

  void _nextState() {
    // Debug helper — left as-is
  }

  ApplicationState get _current => _states[_currentState];

  /// Index-based check that is locale-independent.
  bool get _isApproved => _currentState == 3;
  bool get _isRejected => _currentState == 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHero(),
                    _buildStatusCard(),
                    _buildStepsSection(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            _buildFooter(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (builder) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.bgGrey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppTheme.black,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'application_status'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          GestureDetector(
            onTap: () => SupportBottomSheet.show(context),
            child: Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 10),
              alignment: Alignment.center,
              child: !_isApproved
                  ? Image.asset(
                      "assets/icons/support.png",
                      color: AppTheme.primaryDarkText,
                    )
                  : const SizedBox(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Column(
        children: [
          SizedBox(
            width: 120,
            height: 85,
            child: GestureDetector(
              onTap: _nextState,
              child: Image.asset(
                _current.image,
                width: 120,
                height: 85,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _current.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _current.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.greyDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'submitted'.tr(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.greyDark,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    HelperFunctions.formatSubmittedDate(
                      _signupStatus?.submittedAt,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.black,
                      fontFamily: "InterNew",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (_isApproved)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'driver_id'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.greyDark,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _signupStatus?.driverCode ?? 'not_available_short'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.black,
                        fontFamily: "InterNew",
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'status'.tr(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.greyDark,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _current.badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _current.badgeText,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        fontFamily: "InterNew",
                        color: _current.badgeTextColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE0FBE4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const HeroIcon(
                  HeroIcons.devicePhoneMobile,
                  size: 18,
                  color: AppTheme.greyDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'application_updates_push_note'.tr(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.greyDark,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'what_happens_next'.tr(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(_current.steps.length, (index) {
            final step = _current.steps[index];
            final isLast = index == _current.steps.length - 1;
            return _buildStepItem(step, index + 1, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildStepItem(StepItem step, int number, bool isLast) {
    Color numberBg;
    Color numberTextColor;

    switch (step.status) {
      case StepStatus.completed:
        numberBg = const Color(0xffB3DD7C);
        numberTextColor = AppTheme.black;
        break;
      case StepStatus.active:
        numberBg = AppTheme.primary;
        numberTextColor = AppTheme.black;
        break;
      case StepStatus.rejected:
        numberBg = AppTheme.red;
        numberTextColor = AppTheme.white;
        break;
      case StepStatus.pending:
        numberBg = const Color(0xFFF5F5F5);
        numberTextColor = AppTheme.pendingGrey;
        break;
    }

    final numberWidget = Text(
      '$number',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: numberTextColor,
      ),
    );

    final lineColor = step.status == StepStatus.completed
        ? const Color(0xffB3DD7C)
        : const Color(0xFFE5E5E5);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: numberBg,
                  shape: BoxShape.circle,
                  border: step.status == StepStatus.pending
                      ? Border.all(color: const Color(0xFFE0E0E0), width: 1)
                      : null,
                ),
                alignment: Alignment.center,
                child: numberWidget,
              ),
              if (!isLast)
                Expanded(child: Container(width: 2, color: lineColor)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'InterNew',
                      color: AppTheme.black,
                    ),
                  ),
                  if (step.status == StepStatus.rejected)
                    Text(
                      'step_rejected_short'.tr(),
                      style: const TextStyle(
                        color: Color(0xffFF383C),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (number == 2 && step.status != StepStatus.rejected)
                    Text(
                      'step_1_2_business_days'.tr(),
                      style: const TextStyle(
                        color: AppTheme.primaryDarkText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (number == 3)
                    Text(
                      'step_upon_approval'.tr(),
                      style: const TextStyle(
                        color: AppTheme.greyDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade800,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: _isApproved
          ? ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.maxFinite, 50),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  fontFamily: "InterNew",
                ),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (builder) => const DriverHomeScreen(),
                  ),
                  (route) => false,
                );
              },
              label: Text('  ${'go_to_dashboard'.tr()}'),
              icon: const Icon(Icons.home_filled),
            )
          : RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: 'estimated_review_time'.tr(),
                style: const TextStyle(fontSize: 12, color: Color(0xff6C665B)),
                children: [
                  TextSpan(
                    text: 'estimated_review_time_value'.tr(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff6C665B),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================
// DATA MODELS (unchanged)
// ============================================
enum StepStatus { completed, active, pending, rejected }

class StepItem {
  final String name;
  final String description;
  final StepStatus status;

  StepItem({
    required this.name,
    required this.description,
    required this.status,
  });
}

class ApplicationState {
  final String title;
  final String image;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;
  final Color badgeTextColor;
  final List<StepItem> steps;

  ApplicationState({
    required this.title,
    required this.image,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.steps,
  });
}
