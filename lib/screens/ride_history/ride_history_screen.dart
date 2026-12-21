import 'package:customerapp/core/providers/rides_provider.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/models/ride/ride_models.dart';
import 'package:customerapp/screens/ride_history/completed_ride_detail_screen.dart';
import 'package:customerapp/screens/view_all_rides/b2b_ride_details.dart';
import 'package:customerapp/screens/view_all_rides/widgets/b2b_contract_card.dart';
import 'package:customerapp/utils/HelperFunctions.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:customerapp/widgets/pickup_dropoff_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedSegment = 1;
  final ScrollController _completedScrollController = ScrollController();
  final ScrollController _cancelledScrollController = ScrollController();
  final ScrollController _b2bScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    _completedScrollController.addListener(
      () => _onScroll(_completedScrollController, true),
    );
    _cancelledScrollController.addListener(
      () => _onScroll(_cancelledScrollController, false),
    );
    _b2bScrollController.addListener(() => _onScrollB2B(_b2bScrollController));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<RidesProvider>(context, listen: false);
      provider.loadCompletedRides(refresh: true);
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final provider = Provider.of<RidesProvider>(context, listen: false);

    if (_tabController.index == 0) {
      if (provider.completedRides.isEmpty && !provider.isCompletedLoading) {
        provider.loadCompletedRides(refresh: true);
      }
    } else {
      if (provider.cancelledRides.isEmpty && !provider.isCancelledLoading) {
        provider.loadCancelledRides(refresh: true);
      }
    }
  }

  void _onScroll(ScrollController controller, bool isCompleted) {
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 200) {
      final provider = Provider.of<RidesProvider>(context, listen: false);
      if (isCompleted) {
        provider.loadCompletedRides();
      } else {
        provider.loadCancelledRides();
      }
    }
  }

  void _onScrollB2B(ScrollController controller) {
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 200) {
      final provider = Provider.of<RidesProvider>(context, listen: false);
      provider.loadHistoryB2BRides();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _completedScrollController.dispose();
    _cancelledScrollController.dispose();
    _b2bScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text(
          'ride_history'.tr(),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildSegmentSwitcher(provider),
              const SizedBox(height: 12),
              if (selectedSegment == 1)
                _buildTabBar()
              else if (provider.cancelledRides.length > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Text(
                    'all_ended_contracts'.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              Expanded(
                child: selectedSegment == 1
                    ? TabBarView(
                        controller: _tabController,
                        children: [
                          _buildCompletedRidesList(provider),
                          _buildCancelledRidesList(provider),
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
                          if (provider.historyB2BRides.isEmpty &&
                              !provider.isHistoryB2BLoading) {
                            provider.loadHistoryB2BRides(refresh: true);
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
                          if (provider.completedRides.isEmpty &&
                              !provider.isCompletedLoading) {
                            provider.loadCompletedRides();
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
          Tab(text: 'tab_completed'.tr()),
          Tab(text: 'tab_cancelled'.tr()),
        ],
      ),
    );
  }

  Widget _buildCompletedRidesList(RidesProvider provider) {
    if (provider.isCompletedLoading && provider.completedRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.completedStatus == RidesStatus.error &&
        provider.completedRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_rides'.tr(),
        () => provider.loadCompletedRides(refresh: true),
      );
    }

    if (provider.isCompletedEmpty) {
      return _buildEmptyState('no_completed_rides'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadCompletedRides(refresh: true),
      child: ListView.builder(
        controller: _completedScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        itemCount:
            provider.completedRides.length +
            (provider.completedHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.completedRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildRideCard(
              ride: provider.completedRides[index],
              isCancelled: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCancelledRidesList(RidesProvider provider) {
    if (provider.isCancelledLoading && provider.cancelledRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.cancelledStatus == RidesStatus.error &&
        provider.cancelledRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_rides'.tr(),
        () => provider.loadCancelledRides(refresh: true),
      );
    }

    if (provider.isCancelledEmpty) {
      return _buildEmptyState('no_cancelled_rides'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadCancelledRides(refresh: true),
      child: ListView.builder(
        controller: _cancelledScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        itemCount:
            provider.cancelledRides.length +
            (provider.cancelledHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.cancelledRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildRideCard(
              ride: provider.cancelledRides[index],
              isCancelled: true,
            ),
          );
        },
      ),
    );
  }

  Widget _buildB2BList(RidesProvider provider) {
    if (provider.isHistoryB2BLoading && provider.historyB2BRides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.historyB2BStatus == RidesStatus.error &&
        provider.historyB2BRides.isEmpty) {
      return _buildErrorState(
        provider.errorMessage ?? 'failed_load_contracts'.tr(),
        () => provider.loadHistoryB2BRides(refresh: true),
      );
    }

    if (provider.isHistoryB2BEmpty) {
      return _buildEmptyState('no_ended_contracts'.tr());
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadHistoryB2BRides(refresh: true),
      child: ListView.builder(
        controller: _b2bScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        itemCount:
            provider.historyB2BRides.length +
            (provider.historyB2BHasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == provider.historyB2BRides.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final ride = provider.historyB2BRides[index];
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

  Widget _buildRideCard({required RideItem ride, required bool isCancelled}) {
    return GestureDetector(
      onTap: () {
        if (!isCancelled) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (builder) => CompletedRideDetailScreen(id: ride.id),
            ),
          );
        }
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
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 0),
                        child: buildStatusChip(isCancelled),
                      ),
                    ],
                  ),
                  if (!isCancelled)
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
                    )
                  else
                    const SizedBox(height: 32),
                ],
              ),
              PickupDropoffWidget(
                pickupLocation: ride.pickupAddress,
                dropoffLocation: ride.dropoffAddress,
              ),
              const SizedBox(height: 10),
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
          FittedBox(
            child: enforceLtr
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
          ),
        ],
      ),
    );
  }

  Widget buildStatusChip(bool isCancelled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isCancelled ? const Color(0xffFF383C) : const Color(0xFF34C759),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCancelled
            ? 'status_cancelled_upper'.tr()
            : 'status_completed_upper'.tr(),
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
