import 'package:customerapp/core/providers/earnings_provider.dart';
import 'package:customerapp/models/driver/earnings_models.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/appbar_back_button.dart';
import 'package:customerapp/widgets/appbar_notification_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EarningsProvider>(context, listen: false);
      if (provider.earnings == null) {
        provider.loadEarnings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: const AppbarBackButton(),
        title: Text('earnings_title'.tr()),
        actions: const [NotificationButton()],
      ),
      body: Consumer<EarningsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && !provider.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.isError && !provider.hasData) {
            return _buildErrorState(
              provider.errorMessage ?? 'failed_load_earnings'.tr(),
              () => provider.loadEarnings(),
            );
          }

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: provider.refresh,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildTotalEarningsCard(provider),
                    const SizedBox(height: 20),
                    _buildEarningsOverview(provider),
                    const SizedBox(height: 16),
                    _buildMonthlyEarningsCard(provider),
                    const SizedBox(height: 24),
                    _buildPerformanceSection(provider),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTotalEarningsCard(EarningsProvider provider) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 120,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/earnings_container_bg.png',
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'total_earnings_upper'.tr(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      color: Colors.white.withOpacity(0.7),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    provider.formattedTotalEarnings.replaceAll('.00', ''),
                    style: const TextStyle(
                      fontSize: 45,
                      fontWeight: FontWeight.w600,
                      fontFamily: "InterNew",
                      color: Colors.white,
                      letterSpacing: -0.5,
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

  Widget _buildEarningsOverview(EarningsProvider provider) {
    // final chart = provider.chart;
    // final todayAmount = chart.isNotEmpty ? chart.last.amount : 0.0;
    // final periodAmount = provider.periodEarnings;
    //
    // final maxAmount = chart.isEmpty
    //     ? 1.0
    //     : chart.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    //
    // final barHeights = _getBarHeights(chart, maxAmount);

    // Period label — use labelKey and append "ly" style suffix via a
    // translated suffix key. For English this reads "Daily", "Weekly", etc.
    // For Arabic it stays as the bare word ("يومي").
    // final periodLabel = provider.selectedPeriod.labelKey.tr();

    return Row(
      children: [
        Expanded(
          child: _buildEarningsCard(
            label: 'today'.tr(),
            amount: provider.today != null
                ? '${provider.today!.earnings.toStringAsFixed(0)} ${'sar'.tr()}'
                : '0 ${'sar'.tr()}',
            change: '',
            // change: '+12%',
            barHeights: const [0.4, 0.7, 1, 0.6],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEarningsCard(
            label: 'weekly'.tr(),
            amount: provider.week != null
                ? '${provider.week!.earnings.toStringAsFixed(0)} ${'sar'.tr()}'
                : '0 ${'sar'.tr()}',
            change: '',
            // change: '+8%',
            barHeights: const [0.8, 0.5, 1, 0.6],
          ),
        ),
      ],
    );
  }

  List<double> _getBarHeights(
    List<EarningChartPoint> chart,
    double maxAmount, {
    int offset = 0,
  }) {
    if (chart.isEmpty) return [0.4, 0.7, 0.5, 0.6];
    final count = chart.length;
    final start = offset % count;
    final heights = <double>[];
    for (int i = 0; i < 4; i++) {
      final index = (start + i) % count;
      heights.add(maxAmount > 0 ? chart[index].amount / maxAmount : 0.3);
    }
    return heights;
  }

  Widget _buildEarningsCard({
    required String label,
    required String amount,
    required String change,
    required List<double> barHeights,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: AppTheme.black,
                  ),
                ),
                const SizedBox(height: 6),
                if (change != "")
                  Row(
                    children: [
                      const Icon(
                        Icons.arrow_upward,
                        color: AppTheme.greenAccent,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        change,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.greenAccent,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: barHeights.map((height) {
              return Container(
                width: 6,
                height: 32 * height.clamp(0.15, 1.0),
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
    );
  }

  Widget _buildMonthlyEarningsCard(EarningsProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'earnings_period_monthly'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: Colors.white.withOpacity(0.7),
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  provider.month != null
                      ? '${provider.month!.earnings.toStringAsFixed(0)} ${'sar'.tr()}'
                      : '0 ${'sar'.tr()}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    fontFamily: "InterNew",
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 100,
            height: 100,
            child: Image.asset("assets/images/wallet.png", width: 32),
          ),
        ],
      ),
    );
  }

  // Widget _buildPeriodDropdown(EarningsProvider provider) {
  //   return PopupMenuButton<EarningsPeriod>(
  //     onSelected: (period) {
  //       provider.changePeriod(period);
  //     },
  //     offset: const Offset(0, 20),
  //     color: Colors.transparent,
  //     elevation: 0,
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //     itemBuilder: (context) {
  //       return EarningsPeriod.values.map((period) {
  //         final isSelected = provider.selectedPeriod == period;
  //         return PopupMenuItem<EarningsPeriod>(
  //           value: period,
  //           height: 30,
  //           padding: EdgeInsets.zero,
  //           child: Container(
  //             margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
  //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  //             decoration: BoxDecoration(
  //               color: isSelected ? AppTheme.primary : const Color(0xff2A2A2A),
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             child: Row(
  //               children: [
  //                 Text(
  //                   period.labelKey.tr(),
  //                   style: TextStyle(
  //                     fontSize: 14,
  //                     fontWeight: isSelected
  //                         ? FontWeight.w600
  //                         : FontWeight.w500,
  //                     color: isSelected ? AppTheme.black : Colors.white,
  //                   ),
  //                 ),
  //                 const SizedBox(width: 8),
  //               ],
  //             ),
  //           ),
  //         );
  //       }).toList();
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: const Color(0xff2A2A2A),
  //         borderRadius: BorderRadius.circular(20),
  //       ),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Text(
  //             provider.selectedPeriod.labelKey.tr(),
  //             style: const TextStyle(
  //               fontSize: 13,
  //               color: Colors.white,
  //               fontWeight: FontWeight.w500,
  //             ),
  //           ),
  //           const SizedBox(width: 6),
  //           Icon(
  //             Icons.keyboard_arrow_down,
  //             color: Colors.grey.shade400,
  //             size: 18,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildPerformanceSection(EarningsProvider provider) {
    final totalTrips = provider.totalTrips;
    double acceptanceRate = provider.earnings?.acceptanceRate ?? 0.0;
    double completionRate = provider.earnings?.completionRate ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'updated_performance_analytics_upper'.tr(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: "InterNew",
            color: Colors.grey.shade800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _buildCircularProgress(
                label: 'acceptance_rate'.tr(),
                percentage: acceptanceRate / 100,
                displayText: '${acceptanceRate.toInt()}%',
                trackColor: const Color(0xff505050),
                progressColor: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildCircularProgress(
                label: 'completion_rate'.tr(),
                percentage: completionRate / 100,
                displayText: '${completionRate.toInt()}%',
                trackColor: const Color(0xff505050),
                progressColor: AppTheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCircularProgress({
    required String label,
    required double percentage,
    required String displayText,
    required Color trackColor,
    required Color progressColor,
  }) {
    return Column(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: 0.1,
                  strokeWidth: 18,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(trackColor),
                ),
              ),
              SizedBox(
                width: 140,
                height: 140,
                child: Transform.rotate(
                  angle: math.pi,
                  child: CircularProgressIndicator(
                    value: percentage,
                    strokeWidth: 18,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    strokeCap: StrokeCap.butt,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayText,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
