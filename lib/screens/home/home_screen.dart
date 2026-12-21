import 'dart:async';
import 'dart:developer';

import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/services/firebase_messaging_service.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'package:customerapp/dialogs/confirmation_dialog.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/driver/dashboard_models.dart';
import 'package:customerapp/screens/home/app_drawer.dart';
import 'package:customerapp/screens/home/widgets/active_trip_banner.dart';
import 'package:customerapp/screens/home/widgets/assigned_vehicle_card.dart';
import 'package:customerapp/screens/home/widgets/b2b_card_widget.dart';
import 'package:customerapp/screens/home/widgets/upcoming_ride_widget.dart';
import 'package:customerapp/screens/in_progress_ride/ride_inprogress_screen.dart';
import 'package:customerapp/screens/ride_history/completed_ride_detail_screen.dart';
import 'package:customerapp/screens/ride_history/ride_history_screen.dart';
import 'package:customerapp/screens/verified_chauffeur_screens/earnings_screen.dart';
import 'package:customerapp/screens/view_all_rides/accepted_ride_screen.dart';
import 'package:customerapp/screens/view_all_rides/b2b_ride_details.dart';
import 'package:customerapp/screens/view_all_rides/new_ride_detail_screen.dart';
import 'package:customerapp/screens/view_all_rides/view_all_rides_screen.dart';
import 'package:customerapp/utils/HelperFunctions.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  StreamSubscription<FcmEvent>? _fcmSub;
  DateTime? _lastRefresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    isWhitelineChauffeur = !PrefsManager().getBool(
      PrefsManager.isMarketplaceDriverKey,
    );
    _loadDashboard();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ApiService().registerFcmToken(
        PrefsManager().getString(PrefsManager.fcmToken),
      );
      final notificationsProvider = Provider.of<NotificationsProvider>(
        context,
        listen: false,
      );
      if (notificationsProvider.notifications.isEmpty) {
        notificationsProvider.loadNotifications();
      }
    });
    // ── Listen for FCM events and refresh dashboard ─────────────
    _fcmSub = FirebaseMessagingService.instance.stream.listen((event) {
      log('FCM event in DriverHomeScreen: ${event.type}');

      // Only refresh when the app is actually showing this screen
      if (!mounted) return;

      switch (event.type) {
        case FcmEventType.foreground:
        case FcmEventType.opened:
        case FcmEventType.initial:
          _refreshDashboard();
          // Also refresh the notification bell/list
          Provider.of<NotificationsProvider>(
            context,
            listen: false,
          ).loadNotifications();
          break;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fcmSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Reload dashboard when app comes back to the foreground
    if (state == AppLifecycleState.resumed) {
      _refreshDashboard();
      if (!mounted) return;
      Provider.of<NotificationsProvider>(
        context,
        listen: false,
      ).loadNotifications();
    }
  }

  Future<void> _loadDashboard() async {
    final dashboardProvider = Provider.of<DashboardProvider>(
      context,
      listen: false,
    );
    await dashboardProvider.loadDashboard();
    await dashboardProvider.loadActiveTrip();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshDashboard() async {
    final now = DateTime.now();
    if (_lastRefresh != null &&
        now.difference(_lastRefresh!).inMilliseconds < 800) {
      return; // skip duplicate refresh
    }
    _lastRefresh = now;

    final dashboardProvider = Provider.of<DashboardProvider>(
      context,
      listen: false,
    );
    await dashboardProvider.refreshDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Consumer<DashboardProvider>(
          builder: (context, provider, child) {
            if (provider.status == DashboardStatus.loading || _isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (provider.status == DashboardStatus.error) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        provider.errorMessage ?? 'failed_load_dashboard'.tr(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDashboard,
                        child: Text('retry'.tr()),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = provider.dashboard!;
            final isMarketplace = data.isMarketplaceDriver;

            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppTheme.background,
              drawer: AppDrawer(
                userName: data.driver.fullName,
                userAvatar: data.driver.profilePhotoUrl,
              ),
              body: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshDashboard,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 14),
                            _buildHeader(provider),
                            const SizedBox(height: 14),
                            _buildOnlineCard(provider),
                            const SizedBox(height: 14),
                            _buildStatsRow(provider),
                            const SizedBox(height: 20),

                            // ── B2C Latest Ride ────────────────────
                            _buildSectionHeader(
                              'b2c_latest_ride'.tr(),
                              'view_all'.tr(),
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (builder) => ViewAllRidesScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            _buildB2CLatestRideCard(data.latestB2cRide),
                            const SizedBox(height: 12),

                            // ── B2B Latest Ride ────────────────────
                            _buildSectionHeader(
                              'b2b_latest_ride'.tr(),
                              'view_all'.tr(),
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (builder) =>
                                        ViewAllRidesScreen(selectedSegment: 0),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            _buildB2BLatestRideCard(data.latestB2bRide),
                            const SizedBox(height: 12),

                            // ── Assigned Vehicle ───────────────────
                            if (!isMarketplace &&
                                data.assignedVehicle != null) ...[
                              AssignedVehicleCard(
                                vehicleName: data.assignedVehicle!.fullName,
                                plateNumber: data.assignedVehicle!.plateNumber,
                                vehicleClass:
                                    data.assignedVehicle!.vehicleType ??
                                    'executive_chauffeur'.tr(),
                                imageAsset:
                                    'assets/images/assigned_vehicle.png',
                                onTap: () {},
                              ),
                              const SizedBox(height: 12),
                            ],

                            // ── Earnings Overview ──────────────────
                            if (isMarketplace && data.earnings != null) ...[
                              _buildSectionHeader(
                                'earnings_overview'.tr(),
                                'view_all'.tr(),
                                () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (builder) =>
                                          const EarningsScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              _buildEarningsOverview(provider),
                              const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ActiveTripBanner(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // HEADER
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildHeader(DashboardProvider provider) {
    final driver = provider.driver!;
    final isOnline = provider.isOnline;

    return Row(
      children: [
        Stack(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade200, width: 2),
              ),
              child: ClipOval(child: _buildAvatarImage(driver.profilePhotoUrl)),
            ),
            PositionedDirectional(
              bottom: 2,
              end: 2,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: isOnline ? AppTheme.greenAccent : AppTheme.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  'welcome_back_name',
                  namedArgs: {'name': driver.fullName.split(' ').first},
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'verified_chauffeur'.tr(),
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.verified, color: AppTheme.greenAccent, size: 16),
                ],
              ),
            ],
          ),
        ),
        const NotificationButton(),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            _scaffoldKey.currentState?.openDrawer();
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                "assets/icons/hamburger-menu.png",
                color: AppTheme.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // ONLINE STATUS CARD
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildOnlineCard(DashboardProvider provider) {
    final isOnline = provider.isOnline;
    final isToggling = provider.isTogglingAvailability;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 180,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform(
              alignment: AlignmentDirectional.center.resolve(
                Directionality.of(context),
              ),
              transform: Matrix4.identity()
                ..scale(
                  Directionality.of(context) == ui.TextDirection.rtl
                      ? -1.0
                      : 1.0,
                  1.0,
                  1.0,
                ),
              child: Image.asset(
                'assets/images/driver_${isOnline ? 'online' : 'offline'}.png',
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tr(
                      'you_are_now_status',
                      namedArgs: {
                        'status': isOnline ? 'online'.tr() : 'offline'.tr(),
                      },
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isOnline
                        ? 'you_are_online_desc'.tr()
                        : 'you_are_offline_desc'.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: isToggling
                        ? null
                        : () async {
                            final isCurrentlyOnline = provider.isOnline;
                            final confirmed = await ConfirmActionDialog.show(
                              context,
                              title: isCurrentlyOnline
                                  ? 'confirm_go_offline_title'.tr()
                                  : 'confirm_go_online_title'.tr(),
                              message: isCurrentlyOnline
                                  ? 'confirm_go_offline_message'.tr()
                                  : 'confirm_go_online_message'.tr(),
                              cancelText: 'cancel'.tr(),
                              confirmText: isCurrentlyOnline
                                  ? 'yes_go_offline'.tr()
                                  : 'yes_go_online'.tr(),
                              // icon: isCurrentlyOnline
                              //     ? Icons.wifi_off_rounded
                              //     : Icons.wifi_rounded,
                              confirmColor: isCurrentlyOnline
                                  ? AppTheme.red
                                  : AppTheme.primary,
                              confirmTextColor: isCurrentlyOnline
                                  ? Colors.white
                                  : AppTheme.black,
                            );

                            if (!confirmed) return;

                            try {
                              await provider.toggleAvailability();
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e.toString()),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 60,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isToggling
                            ? Colors.white.withOpacity(0.5)
                            : Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 300),
                        alignment: isOnline
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: AppTheme.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildAvatarImage(String? url) {
    // No URL → fall back to asset
    if (url == null || url.trim().isEmpty) {
      return Image.asset(
        'assets/images/driver_img.png',
        fit: BoxFit.cover,
        width: 56,
        height: 56,
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: 56,
      height: 56,
      loadingBuilder: (context, child, progress) {
        // progress == null → image already loaded
        if (progress == null) return child;

        return Container(
          width: 56,
          height: 56,
          color: Colors.grey.shade100,
          alignment: Alignment.center,
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        // Network failed → fall back to asset
        return Image.asset(
          'assets/images/driver_img.png',
          fit: BoxFit.cover,
          width: 56,
          height: 56,
        );
      },
    );
  }
  // ══════════════════════════════════════════════════════════════════════
  // STATS ROW
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildStatsRow(DashboardProvider provider) {
    final stats = provider.stats!;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (builder) => ViewAllRidesScreen()),
              );
            },
            child: _buildStatCard(
              icon: "assets/icons/assigned_rides.png",
              label: 'assigned_rides'.tr(),
              value: stats.assignedRides.toString(),
              isDark: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) => const RideHistoryScreen(),
                ),
              );
            },
            child: _buildStatCard(
              icon: "assets/icons/building.png",
              label: 'completed_rides'.tr(),
              value: stats.completedRides.toString(),
              isDark: false,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (builder) => ViewAllRidesScreen()),
              );
            },
            child: _buildStatCard(
              icon: "assets/icons/completed.png",
              label: 'new_rides'.tr(),
              value: stats.newRides.toString(),
              isDark: false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 10, end: 10),
      height: 62,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xffEAEAEA), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.1) : null,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4.5),
                  child: Image.asset(
                    icon,
                    color: isDark ? AppTheme.primary : AppTheme.black,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  fontFamily: "InterNew",
                  color: isDark ? AppTheme.primary : AppTheme.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                fontFamily: "Montserrat",
                color: isDark ? AppTheme.primary : Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // SECTION HEADER
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildSectionHeader(String title, String action, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 13,
            fontFamily: "InterNew",
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
            letterSpacing: 0.5,
          ),
        ),
        if (action.isNotEmpty)
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // RIDE CARDS
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildB2CLatestRideCard(LatestRide? ride) {
    if (ride == null || ride.status == "completed") {
      return const EmptyUpcomingRideCard();
    }

    final dateTime = DateTime.tryParse(ride.scheduledDatetime);
    final locale = context.locale.languageCode;
    final date = dateTime != null
        ? DateFormat('d MMM', locale).format(dateTime)
        : 'not_available'.tr();
    final time = dateTime != null
        ? DateFormat('h:mm a', locale).format(dateTime)
        : 'not_available'.tr();

    return UpcomingRideCard(
      tag: ride.vehicleClass ?? 'first_class_fallback'.tr(),
      time: time,
      date: date,
      pickup: ride.pickupAddress,
      dropoff: ride.dropoffAddress,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) {
              if (ride.status == "completed") {
                return CompletedRideDetailScreen(id: ride.id);
              }
              if ([
                "arrived",
                "in_progress",
                "en_route",
                "started",
              ].contains(ride.status)) {
                return RideInProgressScreen(
                  rideId: ride.id,
                  status: ride.status,
                );
              }
              if (ride.status == "accepted") {
                return AcceptedRideDetailScreen(
                  rideId: ride.id,
                  showBanner: false,
                );
              }
              return NewRideDetailScreen(rideId: ride.id);
            },
          ),
        );
      },
    );
  }

  Widget _buildB2BLatestRideCard(LatestRide? ride) {
    if (ride == null) {
      return EmptyUpcomingRideCard(title: 'no_active_contract_assigned'.tr());
    }
    final serviceDaysText = HelperFunctions.formatServiceDays(ride.serviceDays);

    final contract = ride.toB2BContract();

    return B2BCorporateCard(
      companyName: ride.companyName ?? 'corporate_client'.tr(),
      serviceType: ride.vehicleClass ?? serviceDaysText,
      schedule: serviceDaysText,
      pickupTime: _formatTime(ride.scheduledDatetime),
      contractDuration: HelperFunctions.formatContractDuration(ride),
      onViewDetails: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => B2BRideDetailsScreen(contract: contract),
          ),
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // EARNINGS OVERVIEW
  // ══════════════════════════════════════════════════════════════════════

  Widget _buildEarningsOverview(DashboardProvider provider) {
    final todayAmount = provider.todayStats?.earnings ?? 0;
    final weekAmount = provider.weekStats?.earnings ?? 0;
    return Row(
      children: [
        Expanded(
          child: _buildEarningsCard(
            label: 'today'.tr(),
            amount: '${todayAmount.toStringAsFixed(0)} ${'sar'.tr()}',

            barHeights: const [0.4, 0.7, 1, 0.7],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEarningsCard(
            label: 'weekly'.tr(),
            amount: '${weekAmount.toStringAsFixed(0)} ${'sar'.tr()}',

            barHeights: const [0.8, 0.5, 1, 0.6],
          ),
        ),
      ],
    );
  }

  Widget _buildEarningsCard({
    required String label,
    required String amount,
    required List<double> barHeights,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (builder) => const EarningsScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: barHeights.map((height) {
                return Container(
                  width: 7,
                  height: 28 * height.clamp(0.1, 1.0),
                  margin: const EdgeInsetsDirectional.only(start: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════════════════════

  /// Used by the B2B card for its "pickup time" chip — kept as 24-hour
  /// since it's locale-neutral and unambiguous.
  String _formatTime(String dateTimeStr) {
    final dateTime = DateTime.tryParse(dateTimeStr);
    if (dateTime == null) return 'not_available'.tr();
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
