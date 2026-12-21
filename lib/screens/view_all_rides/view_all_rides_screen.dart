import 'package:customerapp/bottomsheets/reject_ride_bottom_sheet.dart';
import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/models/ride/ride_models.dart';
import 'package:customerapp/screens/in_progress_ride/ride_inprogress_screen.dart';
import 'package:customerapp/screens/view_all_rides/accepted_ride_screen.dart';
import 'package:customerapp/screens/view_all_rides/b2b_ride_details.dart';
import 'package:customerapp/screens/view_all_rides/new_ride_detail_screen.dart';
import 'package:customerapp/screens/view_all_rides/widgets/b2b_contract_card.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class ViewAllRidesScreen extends StatefulWidget {
  final int selectedSegment;
  const ViewAllRidesScreen({super.key, this.selectedSegment = 1});

  @override
  State<ViewAllRidesScreen> createState() => _ViewAllRidesScreenState();
}

class _ViewAllRidesScreenState extends State<ViewAllRidesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int selectedSegment;
  final ScrollController _newScrollController = ScrollController();
  final ScrollController _acceptedScrollController = ScrollController();
  final ScrollController _b2bScrollController = ScrollController();

  String? _acceptingRideId;

  @override
  void initState() {
    super.initState();
    selectedSegment = widget.selectedSegment;
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    _newScrollController.addListener(
      () => _onScroll(_newScrollController, true),
    );
    _acceptedScrollController.addListener(
      () => _onScroll(_acceptedScrollController, false),
    );
    _b2bScrollController.addListener(() => _onScrollB2B(_b2bScrollController));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDataForSegment();
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final provider = Provider.of<RidesProvider>(context, listen: false);

    if (_tabController.index == 0) {
      provider.loadNewB2CRides(refresh: true);
    } else {
      provider.loadAcceptedB2CRides(refresh: true);
    }
  }

  void _loadDataForSegment() {
    final provider = Provider.of<RidesProvider>(context, listen: false);
    if (selectedSegment == 1) {
      provider.loadNewB2CRides();
    } else {
      provider.loadB2BRides();
    }
  }

  void _onScroll(ScrollController controller, bool isNew) {
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 200) {
      final provider = Provider.of<RidesProvider>(context, listen: false);
      if (isNew) {
        provider.loadNewB2CRides();
      } else {
        provider.loadAcceptedB2CRides();
      }
    }
  }

  void _onScrollB2B(ScrollController controller) {
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 200) {
      final provider = Provider.of<RidesProvider>(context, listen: false);
      provider.loadB2BRides();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _newScrollController.dispose();
    _acceptedScrollController.dispose();
    _b2bScrollController.dispose();
    super.dispose();
  }

  Future<void> _handleAcceptRide(RideItem ride, RidesProvider provider) async {
    if (_acceptingRideId != null) return;

    setState(() => _acceptingRideId = ride.id);

    try {
      await provider.acceptTrip(ride.id);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AcceptedRideDetailScreen(rideId: ride.id),
        ),
      ).then((_) => _onTabChanged());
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
      if (mounted) setState(() => _acceptingRideId = null);
    }
  }

  Future<void> _handleRejectRide(RideItem ride, RidesProvider provider) async {
    final confirmed = await RejectRideBottomSheet.show(context);
    if (confirmed != true || !mounted) return;

    try {
      await provider.rejectTrip(ride.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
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
          'view_all_rides'.tr(),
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
      body: Consumer<RidesProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              const SizedBox(height: 8),
              _buildSegmentSwitcher(provider),
              const SizedBox(height: 4),
              if (selectedSegment == 1) _buildTabBar(),
              Expanded(
                child: selectedSegment == 1
                    ? TabBarView(
                        controller: _tabController,
                        children: [
                          _buildNewRidesList(provider),
                          _buildAcceptedRidesList(provider),
                        ],
                      )
                    : _buildB2BList(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSegmentSwitcher(RidesProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xffC6DFC9)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  alignment: selectedSegment == 0
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: Container(
                    width: constraints.maxWidth / 2,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryDarkText,
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26),
                        onTap: () {
                          setState(() => selectedSegment = 0);
                          if (provider.b2bRides.isEmpty &&
                              !provider.isB2BLoading) {
                            provider.loadB2BRides(refresh: true);
                          }
                        },
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: "InterNew",
                              fontWeight: selectedSegment == 0
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: selectedSegment == 0
                                  ? Colors.white
                                  : Colors.grey.shade500,
                            ),
                            child: Text('b2b_contracts'.tr()),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26),
                        onTap: () {
                          setState(() => selectedSegment = 1);
                          if (provider.newB2CRides.isEmpty &&
                              !provider.isNewB2CLoading) {
                            provider.loadNewB2CRides();
                          }
                        },
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: "InterNew",
                              fontWeight: selectedSegment == 1
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: selectedSegment == 1
                                  ? Colors.white
                                  : Colors.grey.shade500,
                            ),
                            child: Text('b2c_rides'.tr()),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.black,
        unselectedLabelColor: Colors.grey.shade900,
        labelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          fontFamily: "InterNew",
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          fontFamily: "InterNew",
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppTheme.primaryDarkText, width: 3),
        ),
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: 'tab_new'.tr()),
          Tab(text: 'tab_accepted'.tr()),
        ],
      ),
    );
  }

  Widget _buildNewRidesList(RidesProvider provider) {
    if (provider.isNewB2CLoading && provider.newB2CRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.newB2CStatus == RidesStatus.error &&
        provider.newB2CRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_rides'.tr(),
        () => provider.loadNewB2CRides(refresh: true),
      );
    }

    if (provider.isNewB2CEmpty) {
      return _buildEmptyState('no_new_rides_available'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadNewB2CRides(refresh: true),
      child: ListView.builder(
        controller: _newScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount:
            provider.newB2CRides.length + (provider.newB2CHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.newB2CRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final ride = provider.newB2CRides[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildRideCard(
              ride: ride,
              isAccepted: false,
              provider: provider,
            ),
          );
        },
      ),
    );
  }

  Widget _buildAcceptedRidesList(RidesProvider provider) {
    if (provider.isAcceptedB2CLoading && provider.acceptedB2CRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.acceptedB2CStatus == RidesStatus.error &&
        provider.acceptedB2CRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_rides'.tr(),
        () => provider.loadAcceptedB2CRides(refresh: true),
      );
    }

    if (provider.isAcceptedB2CEmpty) {
      return _buildEmptyState('no_accepted_rides'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadAcceptedB2CRides(refresh: true),
      child: ListView.builder(
        controller: _acceptedScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount:
            provider.acceptedB2CRides.length +
            (provider.acceptedB2CHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.acceptedB2CRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final ride = provider.acceptedB2CRides[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildRideCard(
              ride: ride,
              isAccepted: true,
              provider: provider,
            ),
          );
        },
      ),
    );
  }

  Widget _buildB2BList(RidesProvider provider) {
    if (provider.isB2BLoading && provider.b2bRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.b2bStatus == RidesStatus.error && provider.b2bRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_contracts'.tr(),
        () => provider.loadB2BRides(refresh: true),
      );
    }

    if (provider.isB2BEmpty) {
      return _buildEmptyState('no_b2b_contracts'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadB2BRides(refresh: true),
      child: ListView.builder(
        controller: _b2bScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: provider.b2bRides.length + (provider.b2bHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.b2bRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final ride = provider.b2bRides[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildB2BCard(ride),
          );
        },
      ),
    );
  }

  Widget _buildB2BCard(RideItem ride) {
    final contract = ride.toB2BContract();
    return B2BContractCard(
      contract: contract,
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

  Widget _buildRideCard({
    required RideItem ride,
    required bool isAccepted,
    required RidesProvider provider,
  }) {
    final isAcceptingThis = _acceptingRideId == ride.id;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (builder) => isAccepted
                ? (ride.status == "arrived" ||
                          ride.status == "in_progress" ||
                          ride.status == "completed" ||
                          ride.status == "en_route" ||
                          ride.status == "started")
                      ? RideInProgressScreen(
                          rideId: ride.id,
                          status: ride.status,
                        )
                      : AcceptedRideDetailScreen(
                          rideId: ride.id,
                          showBanner: false,
                        )
                : NewRideDetailScreen(rideId: ride.id),
          ),
        ).then((_) => _onTabChanged());
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          margin: const EdgeInsetsDirectional.only(start: 4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primary, width: 1),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 0),
                    child: buildStatusChip(isAccepted),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.grey.shade900,
                      size: 20,
                    ),
                  ),
                ],
              ),
              PickupDropoffWidget(
                pickupLocation: ride.pickupAddress,
                dropoffLocation: ride.dropoffAddress,
              ),
              const SizedBox(height: 10),
              if (!isAccepted) ...[
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 45,
                        child: OutlinedButton(
                          onPressed: isAcceptingThis
                              ? null
                              : () => _handleRejectRide(ride, provider),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.red,
                            side: BorderSide(
                              color: Colors.grey.shade500,
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,

                            child: Text(
                              'reject_ride'.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: "InterNew",
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          onPressed: isAcceptingThis
                              ? null
                              : () => _handleAcceptRide(ride, provider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isAcceptingThis
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'accept_ride'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: "InterNew",
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoItem(
                        icon: "assets/icons/calendar_filled.png",
                        label: 'date_label'.tr(),
                        value: ride.formattedDate,
                        enforceLtr: true,
                      ),
                      _buildInfoItem(
                        icon: "assets/icons/trip.png",
                        label: 'estimate_distance'.tr(),
                        value: ride.distanceKm != null
                            ? '${ride.distanceKm} km'
                            : 'not_available'.tr(),
                        enforceLtr: true,
                      ),
                      _buildInfoItem(
                        icon: "assets/icons/duration.png",
                        label: 'estimate_time'.tr(),
                        value: ride.durationMinutes != null
                            ? '${ride.durationMinutes} ${'minutes_short'.tr()}'
                            : 'not_available'.tr(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required String icon,
    required String label,
    required String value,
    bool enforceLtr = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppTheme.bgGrey,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Image.asset(
                icon,
                color: AppTheme.primaryDarkText,
                width: 18,
              ),
            ),
          ),
          enforceLtr
              ? Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.black,
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.black,
                  ),
                ),
        ],
      ),
    );
  }

  Widget buildStatusChip(bool isAccepted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isAccepted ? const Color(0xff00C3D0) : const Color(0xFFFFCC00),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isAccepted ? 'status_accepted_upper'.tr() : 'status_new_upper'.tr(),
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

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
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
    );
  }
}
