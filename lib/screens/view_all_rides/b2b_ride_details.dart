import 'package:customerapp/core/providers/b2b_provider.dart';
import 'package:customerapp/dialogs/confirmation_dialog.dart';
import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/map_launcher.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class B2BRideDetailsScreen extends StatefulWidget {
  final B2BContract contract;
  const B2BRideDetailsScreen({super.key, required this.contract});

  @override
  State<B2BRideDetailsScreen> createState() => _B2BRideDetailsScreenState();
}

class _B2BRideDetailsScreenState extends State<B2BRideDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<B2BProvider>().loadTrip(widget.contract.id);
    });
  }

  Future<void> _onStart() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'confirm_start_ride_title'.tr(),
      message: 'confirm_start_ride_message'.tr(),
      cancelText: 'cancel'.tr(),
      confirmText: 'start_ride'.tr(),
    );
    if (!confirmed || !mounted) return;

    try {
      await context.read<B2BProvider>().startRide();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('ride_started_snackbar'.tr())));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _onStop() async {
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'confirm_end_ride_title'.tr(),
      message: 'confirm_end_ride_message'.tr(),
      cancelText: 'cancel'.tr(),
      confirmText: 'end_ride'.tr(),
    );
    if (!confirmed || !mounted) return;

    try {
      await context.read<B2BProvider>().stopRide();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('ride_ended_snackbar'.tr())));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text(
          'b2b_ride_details'.tr(),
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
      body: Consumer<B2BProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.trip == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.isError && provider.trip == null) {
            return _buildErrorState(
              provider.error ?? 'failed_load_ride'.tr(),
              () => provider.loadTrip(widget.contract.id, refresh: true),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildCompanyHeader(),
                  const SizedBox(height: 20),
                  _buildContractDurationCard(),
                  const SizedBox(height: 16),
                  _buildRideOccurrenceCard(provider),
                  const SizedBox(height: 16),
                  _buildRouteCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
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

  Widget _buildCompanyHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.black,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.business_center,
              color: Color(0xffB3DD7C),
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'company_label'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Montserrat",
                    color: widget.contract.isEnded
                        ? AppTheme.greyText
                        : AppTheme.primary,
                  ),
                ),
                Text(
                  widget.contract.companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractDurationCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 16),
          decoration: BoxDecoration(
            color: AppTheme.bgGrey,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xffD8D8D8), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade100.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(
                    "assets/icons/contract_icon.png",
                    width: 19,
                    color: widget.contract.isEnded
                        ? AppTheme.greyText
                        : AppTheme.primaryDarkText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'contract_duration_upper'.tr(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: "InterNew",
                        color: Colors.grey.shade800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Text(
                    'contract_status_active_lower'.tr(),
                    // widget.contract.contractDuration,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: "InterNew",
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDurationInfoItem(
                      icon: Icons.calendar_today,
                      label: 'start_date_upper'.tr(),
                      value: widget.contract.startDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildDurationInfoItem(
                      icon: Icons.calendar_today_sharp,
                      label: widget.contract.isEnded
                          ? 'ended_on_upper'.tr()
                          : 'end_date_upper'.tr(),
                      value: widget.contract.endDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildDurationInfoItem(
                      icon: Icons.access_time_filled_outlined,
                      label: 'job_duration_upper'.tr(),
                      value:
                          "${widget.contract.pickupTime} - ${widget.contract.dropoffTime}",
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildDurationInfoItem(
                      icon: Icons.access_time_filled_outlined,
                      label: 'pickup_time_upper'.tr(),
                      value: widget.contract.pickupTime,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: -12,
          left: 0,
          right: 0,
          child: Center(
            child: Image.asset("assets/images/contract_clip.png", width: 100),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    // Detect the "ended" style by comparing against the translated
    // ended_on label — logic stays the same, just language-agnostic now.
    final isEndedStyle = label == 'ended_on_upper'.tr();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isEndedStyle ? const Color(0xffFF383C) : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: isEndedStyle ? Colors.white : Colors.grey.shade600,
                size: 14,
              ),
              const SizedBox(width: 6),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: isEndedStyle ? Colors.white : Colors.grey.shade800,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsGeometry.directional(start: 4.0),
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isEndedStyle ? Colors.white : AppTheme.black,
                  fontFamily: "InterNew",
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideOccurrenceCard(B2BProvider provider) {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    const dayIndex = {
      'Sun': 0,
      'Mon': 1,
      'Tue': 2,
      'Wed': 3,
      'Thu': 4,
      'Fri': 5,
      'Sat': 6,
    };

    final activeIndices = widget.contract.serviceDays
        .map((d) => dayIndex[d])
        .whereType<int>()
        .toSet();

    final todayIndex = DateTime.now().weekday % 7;
    final isTodayServiceDay = activeIndices.contains(todayIndex);
    final showActionButton = !widget.contract.isEnded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: widget.contract.isEnded
                    ? AppTheme.greyText
                    : AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'ride_occurrence_upper'.tr(),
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
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days.map((d) {
              return Text(
                d,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final isActive = activeIndices.contains(index);
              final isToday = index == todayIndex;

              return Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isActive
                      ? (widget.contract.isEnded
                            ? AppTheme.greyText
                            : AppTheme.primary)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(isActive ? 8 : 100),
                  border: Border.all(
                    color: isToday && !widget.contract.isEnded
                        ? Colors.white
                        : (isActive
                              ? (widget.contract.isEnded
                                    ? AppTheme.greyText
                                    : AppTheme.primary)
                              : Colors.white),
                    width: isToday ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    days[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      color: isActive ? AppTheme.black : Colors.white,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          if (showActionButton) _buildStartStopButton(provider),
        ],
      ),
    );
  }

  Widget _buildStartStopButton(B2BProvider provider) {
    final ongoing = provider.isOngoing;
    final busy = provider.isBusy;

    return ElevatedButton(
      onPressed: busy ? null : (ongoing ? _onStop : _onStart),
      style: ElevatedButton.styleFrom(
        foregroundColor: AppTheme.black,
        backgroundColor: Colors.white,
        disabledBackgroundColor: Colors.white.withOpacity(0.5),
        minimumSize: const Size(double.maxFinite, 47),
      ),
      child: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black,
              ),
            )
          : Text(
              ongoing ? 'end_ride_upper'.tr() : 'start_ride_upper'.tr(),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: "InterNew",
              ),
            ),
    );
  }

  Widget _buildRouteCard() {
    return GestureDetector(
      onTap: () => MapLauncher.openDirections(
        pickupAddress: widget.contract.pickup,
        dropoffAddress: widget.contract.dropoff,
        context: context,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade100.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: PickupDropoffWidget(
                      pickupLocation: widget.contract.pickup,
                      dropoffLocation: widget.contract.dropoff,
                      color: widget.contract.isEnded
                          ? AppTheme.greyText
                          : AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 1),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.contract.isEnded
                          ? AppTheme.greyText
                          : AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.directions,
                      color: AppTheme.black,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            _buildMapPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview() {
    return Container(
      height: 110,
      decoration: const BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        image: DecorationImage(
          image: AssetImage('assets/images/map_image.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: widget.contract.isEnded
                ? AppTheme.greyText
                : AppTheme.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: const Icon(Icons.location_on, color: Colors.black, size: 16),
        ),
      ),
    );
  }
}
