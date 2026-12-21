import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/models/ride/ride_models.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/models/ride/trip_status.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/in_progress_ride/financial_summary_widget.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:location/location.dart' as loc;
import 'dart:ui' as ui;
import '../../core/services/location_service.dart';

class RideInProgressScreen extends StatefulWidget {
  final String rideId;
  final String status;

  const RideInProgressScreen({
    super.key,
    required this.rideId,
    required this.status,
  });

  @override
  State<RideInProgressScreen> createState() => _RideInProgressScreenState();
}

class _RideInProgressScreenState extends State<RideInProgressScreen> {
  int _currentStep = 0; // 0=ROUTE, 1=ARRIVED, 2=IN TRIP, 3=DONE
  final int _totalSteps = 4;
  bool _isActionInFlight = false;

  TripCompletionResponse? _completionSummary;
  late final RidesProvider _ridesProvider;

  /// Step labels resolved at build time so they follow the current locale.
  List<String> get stepLabels => [
    'step_route'.tr(),
    'step_arrived'.tr(),
    'step_in_trip'.tr(),
    'step_done'.tr(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ridesProvider = context.read<RidesProvider>();
      _syncStepFromStatus(widget.status);
      _ridesProvider.loadTripDetail(widget.rideId, refresh: true);

      _ridesProvider.addListener(_onProviderChanged);

      _checkLocationOnInit();
    });
  }

  @override
  void dispose() {
    _ridesProvider.removeListener(_onProviderChanged);
    super.dispose();
  }

  Future<void> _checkLocationOnInit() async {
    final location = loc.Location();

    bool serviceEnabled = await location.serviceEnabled();

    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();

      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('location_required_to_continue'.tr())),
        );
        return;
      }
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }

  void _onProviderChanged() {
    final provider = context.read<RidesProvider>();
    final result = provider.lastLocationResult;
    if (result == null) return;

    provider.clearLocationResult();

    if (!mounted) return;

    switch (result) {
      case LocationResult.success:
        break;

      case LocationResult.serviceDisabled:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('please_turn_on_location'.tr()),
            action: SnackBarAction(
              label: 'open'.tr(),
              onPressed: () => LocationService().openLocationSettings(),
            ),
          ),
        );
        break;

      case LocationResult.permissionDenied:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('location_permission_required'.tr())),
        );
        break;

      case LocationResult.permissionDeniedForever:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('location_permission_blocked'.tr()),
            action: SnackBarAction(
              label: 'settings'.tr(),
              onPressed: () => LocationService().openAppSettings(),
            ),
          ),
        );
        break;

      case LocationResult.error:
        break;
    }
  }

  void _syncStepFromStatus(String status) {
    switch (status) {
      case 'assigned':
      case 'en_route':
        _currentStep = 0;
        break;
      case 'arrived':
        _currentStep = 1;
        break;
      case 'started':
      case 'in_progress':
        _currentStep = 2;
        break;
      case 'completed':
        _currentStep = 3;
        break;
      default:
        _currentStep = 0;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text(
          _currentStep == 3 ? 'ride_completed'.tr() : 'ride_in_progress'.tr(),
        ),
        actions: const [NotificationButton()],
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Consumer<RidesProvider>(
        builder: (context, provider, child) {
          if (provider.isTripDetailLoading && provider.tripDetail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.isTripDetailError && provider.tripDetail == null) {
            return _buildErrorState(
              provider.tripDetailError ?? 'failed_load_trip'.tr(),
              () => provider.loadTripDetail(widget.rideId, refresh: true),
            );
          }

          final ride = provider.tripDetail;
          if (ride == null) {
            return _buildErrorState(
              'trip_not_found'.tr(),
              () => provider.loadTripDetail(widget.rideId, refresh: true),
            );
          }

          return Stack(
            children: [
              if (_currentStep != 3) _buildMapBackground(),

              Positioned(top: 0, left: 0, right: 0, child: _buildTopCarImage()),

              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: _buildStatusTimeline(),
              ),

              if (_currentStep == 3 && _completionSummary != null)
                Positioned(
                  top: 230,
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: FinancialSummaryWidget(
                    earnings: _completionSummary!.earned != null
                        ? '${_completionSummary!.earned!.toStringAsFixed(2)} ${'sar'.tr()}'
                        : '-',
                    completedDate: _completionSummary!.formattedDate,
                    completedTime: _completionSummary!.formattedTime,
                    tripType:
                        _completionSummary!.vehicleClass ??
                        'standard_fallback'.tr(),
                    pickupLocation: _completionSummary!.pickupAddress,
                    pickupAddress: _completionSummary!.pickupAddress,
                    dropoffLocation: _completionSummary!.dropoffAddress,
                    dropoffAddress: _completionSummary!.dropoffAddress,
                    onBackToDashboard: () async {
                      if (!mounted) return;

                      await Future.delayed(const Duration(milliseconds: 50));
                      if (!mounted) return;
                      Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const DriverHomeScreen(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                )
              else
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: _buildBottomSheet(ride, provider),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopCarImage() {
    return GestureDetector(
      onTap: () {
        _syncStepFromStatus(context.read<RidesProvider>().tripDetail!.status);
      },
      child: SizedBox(
        width: double.maxFinite,
        child: Image.asset(
          'assets/images/ride_inprogress.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildStatusTimeline() {
    String statusTextKey = 'on_the_way';
    String subTextKey = 'to_pickup';

    if (_currentStep == 0) {
      statusTextKey = 'on_the_way';
      subTextKey = 'to_pickup';
    } else if (_currentStep == 1) {
      statusTextKey = 'arrived_at_pickup';
      subTextKey = 'arrived_waiting';
    } else if (_currentStep == 2) {
      statusTextKey = 'in_trip';
      subTextKey = 'passenger_onboard';
    } else if (_currentStep == 3) {
      statusTextKey = 'ride_completed_status';
      subTextKey = 'trip_successfully_finished';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Text(
            statusTextKey.tr(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subTextKey.tr(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppTheme.greyDark,
            ),
          ),
          const SizedBox(height: 20),
          Column(
            children: [
              Row(
                children: List.generate(_totalSteps * 2 - 1, (index) {
                  if (index.isOdd) {
                    final connectorStep = index ~/ 2;
                    final isActive = connectorStep < _currentStep + 1;
                    return Expanded(flex: 3, child: _buildConnector(isActive));
                  }
                  return _buildStepCircle(index ~/ 2);
                }),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(_totalSteps * 2 - 1, (index) {
                  if (index.isOdd) {
                    return const Expanded(flex: 3, child: SizedBox());
                  }
                  final stepIndex = index ~/ 2;
                  return Text(
                    stepLabels[stepIndex],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      color: _currentStep >= stepIndex
                          ? AppTheme.primaryDarkText
                          : AppTheme.primary,
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapBackground() {
    return Container(
      margin: const EdgeInsets.only(top: 230),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/map_image2.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildConnector(bool isActive) {
    return SizedBox(
      height: 1.4,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 4.0;
          const dashSpace = 2.0;
          final dashCount = (constraints.maxWidth / (dashWidth + dashSpace))
              .floor();

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              dashCount,
              (_) => Container(
                width: dashWidth,
                height: 2,
                margin: const EdgeInsetsDirectional.only(end: dashSpace),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.primaryDarkText
                      : AppTheme.primaryDisable,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepCircle(int stepIndex) {
    final isCompleted = stepIndex < _currentStep;
    final isCurrent = stepIndex == _currentStep;
    final isActive = isCompleted || isCurrent;

    return Expanded(
      flex: 1,
      child: Center(
        child: Container(
          width: 18,
          height: 18,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive
                  ? AppTheme.primaryDarkText
                  : AppTheme.primaryDisable,
              width: 1.5,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppTheme.primaryDarkText
                  : AppTheme.primaryDisable,
            ),
            child: const Icon(Icons.check, size: 12, color: AppTheme.white),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveRouteButton(TripDetail ride) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => _openLiveRoute(ride),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppTheme.black,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset("assets/icons/navigation.png", width: 12),
                  const SizedBox(width: 8),
                  Text(
                    'live_route'.tr(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      color: Colors.white,
                      letterSpacing: 0.5,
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

  Future<void> _openLiveRoute(TripDetail ride) async {
    final targetLat = _currentStep == 0 ? ride.pickupLat : ride.dropoffLat;
    final targetLng = _currentStep == 0 ? ride.pickupLng : ride.dropoffLng;
    final targetAddr = _currentStep == 0
        ? ride.pickupAddress
        : ride.dropoffAddress;

    Uri uri;
    if (targetLat != null && targetLng != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&destination=$targetLat,$targetLng'
        '&travelmode=driving',
      );
    } else {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&destination=${Uri.encodeComponent(targetAddr)}'
        '&travelmode=driving',
      );
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('could_not_open_navigation'.tr())));
    }
  }

  Widget _buildBottomSheet(TripDetail ride, RidesProvider provider) {
    final isBusy =
        provider.isMarkingArrived ||
        provider.isStartingTrip ||
        provider.isCompletingTrip;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return Column(
      children: [
        _buildLiveRouteButton(ride),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(24),
              topEnd: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                width: 80,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (_currentStep != 1) Row(children: [_buildEstTimeCard(ride)]),
              PickupDropoffWidget(
                pickupLocation: ride.pickupAddress,
                dropoffLocation: ride.dropoffAddress,
              ),
              const SizedBox(height: 20),
              _buildPassengerCard(ride),
              const SizedBox(height: 20),
              Directionality(
                textDirection: isRtl
                    ? ui.TextDirection.rtl
                    : ui.TextDirection.ltr,
                child: SlideAction(
                  key: ValueKey('slide_$_currentStep'),
                  sliderButtonIcon: SizedBox(
                    height: 18,
                    width: 18,
                    child: Icon(
                      isRtl ? Icons.chevron_left : Icons.chevron_right,
                      color: Colors.black,
                      size: 19,
                    ),
                  ),
                  submittedIcon: const Icon(Icons.done, color: AppTheme.black),
                  sliderButtonIconPadding: 16,
                  sliderButtonYOffset: -3,
                  innerColor: Colors.white,
                  outerColor: AppTheme.primary,
                  borderRadius: 30,
                  elevation: 0,
                  height: 60,
                  text: _getSlideButtonText(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black,
                  ),
                  onSubmit: isBusy
                      ? null
                      : () async {
                          await _onSlideSubmit(ride, provider);
                          return null;
                        },
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onSlideSubmit(TripDetail ride, RidesProvider provider) async {
    try {
      if (_currentStep == 0) {
        await provider.markArrived(ride.id);
        if (!mounted) return;
        setState(() => _currentStep = 1);
      } else if (_currentStep == 1) {
        await provider.startTrip(ride.id);
        if (!mounted) return;
        setState(() => _currentStep = 2);
      } else if (_currentStep == 2) {
        final summary = await provider.completeTrip(ride.id);
        final dashboard = context.read<DashboardProvider>();
        dashboard.refreshActiveTripAfterStatusChange(wasCompleted: true);
        if (!mounted) return;
        setState(() {
          _completionSummary = summary;
          _currentStep = 3;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      _isActionInFlight = false;
    }
  }

  Widget _buildEstTimeCard(TripDetail ride) {
    final isRoute = _currentStep == 0;
    final timeText = isRoute
        ? ride.formattedTime
        : (ride.durationMinutes != null
              ? '~${ride.durationMinutes} ${'minutes_short'.tr()}'
              : 'not_available'.tr());

    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.bgGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Image.asset(
                "assets/icons/duration.png",
                color: AppTheme.primaryDarkText,
                width: 15,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isRoute
                    ? 'pickup_time_label'.tr()
                    : 'dropoff_estimated_time'.tr(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.greyText,
                ),
              ),
              Text(
                timeText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerCard(TripDetail ride) {
    final passenger = ride.passenger;

    return Container(
      height: 67,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xffF8F8F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
              image:
                  passenger?.profilePhotoUrl != null &&
                      passenger!.profilePhotoUrl!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(passenger.profilePhotoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child:
                passenger?.profilePhotoUrl == null ||
                    passenger!.profilePhotoUrl!.isEmpty
                ? const Icon(Icons.person, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'passenger_upper'.tr(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.greyText,
                  ),
                ),
                Text(
                  (passenger?.fullName == null || passenger!.fullName!.isEmpty)
                      ? 'passenger_fallback'.tr()
                      : passenger.fullName!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: AppTheme.black,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: passenger == null
                  ? null
                  : () => _callPassenger(passenger.phone),
              icon: const Icon(
                Icons.phone,
                color: AppTheme.primaryDarkText,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callPassenger(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await Clipboard.setData(ClipboardData(text: phone));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('phone_copied', namedArgs: {'phone': phone})),
          ),
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: phone));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('phone_copied', namedArgs: {'phone': phone})),
        ),
      );
    }
  }

  String _getSlideButtonText() {
    switch (_currentStep) {
      case 0:
        return 'slide_to_arrive'.tr();
      case 1:
        return 'slide_to_start_trip'.tr();
      case 2:
        return 'slide_to_complete_trip'.tr();
      case 3:
        return 'trip_complete'.tr();
      default:
        return 'slide_to_arrive'.tr();
    }
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.black,
              ),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
