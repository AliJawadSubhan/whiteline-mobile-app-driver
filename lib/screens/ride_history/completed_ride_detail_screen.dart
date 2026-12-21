import 'package:customerapp/core/api/rides_api_service.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/ride/trip_details.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui' as ui;

class CompletedRideDetailScreen extends StatefulWidget {
  final String id;
  const CompletedRideDetailScreen({super.key, required this.id});

  @override
  State<CompletedRideDetailScreen> createState() =>
      _CompletedRideDetailScreenState();
}

class _CompletedRideDetailScreenState extends State<CompletedRideDetailScreen> {
  final RidesApiService _ridesApiService = RidesApiService();

  TripDetail? _tripDetail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTripDetail();
  }

  Future<void> _fetchTripDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final trip = await _ridesApiService.getTripDetail(widget.id);
      if (!mounted) return;
      setState(() {
        _tripDetail = trip;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text('completed_ride'.tr()),
        actions: const [NotificationButton()],
        centerTitle: true,
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    final trip = _tripDetail;
    if (trip == null) {
      return _buildErrorState();
    }

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _fetchTripDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffE5E7EB)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 20,
                        ),
                        child: PickupDropoffWidget(
                          isBold: true,
                          pickupLocation: trip.pickupAddress,
                          dropoffLocation: trip.dropoffAddress,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Image.asset(
                        "assets/images/map_image2.png",
                        height: 180,
                        width: double.maxFinite,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: _buildInfoGrid(trip),
                      ),
                    ],
                  ),
                  PositionedDirectional(
                    end: 8,
                    top: 8,
                    child: buildStatusChip(trip.status),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildPassengerCard(trip),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'failed_load_trip'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontFamily: "InterNew",
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchTripDetail,
              icon: const Icon(Icons.refresh),
              label: Text('retry'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoGrid(TripDetail trip) {
    final dateValue = "${trip.formattedDate} ${trip.formattedTime}";
    final distanceValue = trip.distanceKm != null
        ? '${trip.distanceKm} km'
        : 'not_available'.tr();
    final earningValue = trip.driverPayout != null
        ? '${trip.driverPayout} ${'sar'.tr()}'
        : 'not_available'.tr();

    final dateDisplay = '$dateValue';

    return Column(
      children: [
        Row(
          spacing: isWhitelineChauffeur ? 6 : 10,
          children: [
            Expanded(
              child: _buildInfoItem(
                icon: "assets/icons/calendar_filled.png",
                label: 'date_label'.tr(),
                value: dateDisplay,
                enforceLtr: true, // ← date: force LTR
              ),
            ),
            Expanded(
              child: _buildInfoItem(
                icon: "assets/icons/duration.png",
                label: 'estimate_time'.tr(),
                value: trip.durationMinutes != null
                    ? '${trip.durationMinutes} ${'minutes_short'.tr()}'
                    : 'not_available'.tr(),
              ),
            ),
            if (isWhitelineChauffeur)
              Expanded(
                child: _buildInfoItem(
                  icon: "assets/icons/trip.png",
                  label: 'estimate_distance'.tr(),
                  value: distanceValue,
                  enforceLtr: true, // ← distance: force LTR
                ),
              ),
          ],
        ),
        if (!isWhitelineChauffeur) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: "assets/icons/trip.png",
                  label: 'estimate_distance'.tr(),
                  value: distanceValue,
                  enforceLtr: true, // ← distance: force LTR
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoItem(
                  icon: "assets/icons/wallet.png",
                  label: 'earning'.tr(),
                  value: earningValue,
                  isDark: true,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildInfoItem({
    required String icon,
    required String label,
    required String value,
    bool isDark = false,
    bool enforceLtr = false, // ← new flag
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isDark || isWhitelineChauffeur ? 8 : 10,
        horizontal: isWhitelineChauffeur ? 2 : 9,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.black : AppTheme.bgGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
                icon,
                color: AppTheme.primaryDarkText,
                width: 15,
              ),
            ),
          ),
          SizedBox(width: isWhitelineChauffeur ? 2 : 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: isWhitelineChauffeur ? 9 : 10,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
                ),
                FittedBox(
                  child: enforceLtr
                      ? Directionality(
                          textDirection: ui.TextDirection.ltr,
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isDark
                                  ? 14
                                  : isWhitelineChauffeur
                                  ? 11
                                  : 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.primary : AppTheme.black,
                            ),
                          ),
                        )
                      : Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isDark
                                ? 14
                                : isWhitelineChauffeur
                                ? 11
                                : 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppTheme.primary : AppTheme.black,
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

  Widget _buildPassengerCard(TripDetail trip) {
    final passenger = trip.passenger;
    final name = (passenger?.fullName == null || passenger!.fullName!.isEmpty)
        ? 'passenger_fallback'.tr()
        : passenger.fullName!;
    final photoUrl = passenger?.profilePhotoUrl;
    final phone = passenger?.phone;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
              image: photoUrl != null && photoUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(photoUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: photoUrl == null || photoUrl.isEmpty
                ? Center(
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: "InterNew",
                        color: AppTheme.primaryDarkText,
                      ),
                    ),
                  )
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
                  name,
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
              onPressed: phone != null && phone.isNotEmpty
                  ? () => _callPassenger(phone)
                  : null,
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.phone,
                color: phone != null && phone.isNotEmpty
                    ? AppTheme.primaryDarkText
                    : Colors.grey.shade400,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _callPassenger(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Widget buildStatusChip(String status) {
    final chip = _statusChipStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: chip.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        chip.label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFamily: "InterNew",
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  _StatusChipStyle _statusChipStyle(String status) {
    switch (status) {
      case 'completed':
        return _StatusChipStyle(
          label: 'status_completed_upper'.tr(),
          color: const Color(0xFF34C759),
        );
      case 'cancelled':
        return _StatusChipStyle(
          label: 'status_cancelled_upper'.tr(),
          color: const Color(0xFFFF3B30),
        );
      case 'in_progress':
        return _StatusChipStyle(
          label: 'status_in_progress_upper'.tr(),
          color: const Color(0xFF007AFF),
        );
      case 'arrived':
        return _StatusChipStyle(
          label: 'status_arrived_upper'.tr(),
          color: const Color(0xFFFF9500),
        );
      case 'en_route':
        return _StatusChipStyle(
          label: 'status_en_route_upper'.tr(),
          color: const Color(0xFF5856D6),
        );
      case 'assigned':
        return _StatusChipStyle(
          label: 'status_assigned_upper'.tr(),
          color: const Color(0xFF8E8E93),
        );
      default:
        return _StatusChipStyle(
          label: status.toUpperCase(),
          color: const Color(0xFF8E8E93),
        );
    }
  }
}

class _StatusChipStyle {
  final String label;
  final Color color;
  const _StatusChipStyle({required this.label, required this.color});
}
