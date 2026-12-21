// lib/models/driver/earnings_models.dart

import 'package:easy_localization/easy_localization.dart';

class EarningsResponse {
  final double totalEarnings;
  final int totalTrips;
  final double periodEarnings;
  final List<EarningChartPoint> chart;
  final double? acceptanceRate;
  final double? completionRate;
  final String period;
  final List<EarningTransaction> transactions;
  final Map<String, PeriodStat> periodStats;

  EarningsResponse({
    required this.totalEarnings,
    required this.totalTrips,
    required this.periodEarnings,
    required this.chart,
    required this.period,
    required this.acceptanceRate,
    required this.completionRate,
    required this.transactions,
    required this.periodStats,
  });

  factory EarningsResponse.fromJson(Map<String, dynamic> json) {
    final rawStats = json['period_stats'] as Map<String, dynamic>? ?? {};
    final stats = <String, PeriodStat>{};
    rawStats.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        stats[key] = PeriodStat.fromJson(value);
      }
    });

    return EarningsResponse(
      totalEarnings: (json['total_earnings'] ?? 0).toDouble(),
      totalTrips: json['total_trips'] ?? 0,
      periodEarnings: (json['period_earnings'] ?? 0).toDouble(),
      chart:
          (json['chart'] as List?)
              ?.map((e) => EarningChartPoint.fromJson(e))
              .toList() ??
          [],
      period: json['period'] ?? 'week',
      completionRate: (json['completion_rate'] ?? 0).toDouble(),
      acceptanceRate: (json['acceptance_rate'] ?? 0).toDouble(),
      transactions:
          (json['transactions'] as List?)
              ?.map((e) => EarningTransaction.fromJson(e))
              .toList() ??
          [],
      periodStats: stats,
    );
  }

  // Convenience getters
  PeriodStat? get today => periodStats['today'];
  PeriodStat? get week => periodStats['week'];
  PeriodStat? get month => periodStats['month'];
  PeriodStat? get year => periodStats['year'];
  PeriodStat? get total => periodStats['total'];

  String get formattedTotalEarnings =>
      '${totalEarnings.toStringAsFixed(2)} ${'sar'.tr()}';
  String get formattedPeriodEarnings =>
      '${periodEarnings.toStringAsFixed(2)} ${'sar'.tr()}';
}

class PeriodStat {
  final double earnings;
  final int assignedRides;
  final int newRides;
  final int acceptedRides;
  final int completedRides;
  final int cancelledRides;
  final double acceptanceRate;
  final double completionRate;

  PeriodStat({
    required this.earnings,
    required this.assignedRides,
    required this.newRides,
    required this.acceptedRides,
    required this.completedRides,
    required this.cancelledRides,
    required this.acceptanceRate,
    required this.completionRate,
  });

  factory PeriodStat.fromJson(Map<String, dynamic> json) {
    return PeriodStat(
      earnings: (json['earnings'] ?? 0).toDouble(),
      assignedRides: json['assigned_rides'] ?? 0,
      newRides: json['new_rides'] ?? 0,
      acceptedRides: json['accepted_rides'] ?? 0,
      completedRides: json['completed_rides'] ?? 0,
      cancelledRides: json['cancelled_rides'] ?? 0,
      acceptanceRate: (json['acceptance_rate'] ?? 0).toDouble(),
      completionRate: (json['completion_rate'] ?? 0).toDouble(),
    );
  }
}

class EarningChartPoint {
  final String bucket;
  final double amount;

  EarningChartPoint({required this.bucket, required this.amount});

  factory EarningChartPoint.fromJson(Map<String, dynamic> json) {
    return EarningChartPoint(
      bucket: json['bucket'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

class EarningTransaction {
  final String id;
  final String driverId;
  final String bookingId;
  final double baseFareEarned;
  final double distanceCharge;
  final double tip;
  final double totalEarned;
  final String earnedAt;

  EarningTransaction({
    required this.id,
    required this.driverId,
    required this.bookingId,
    required this.baseFareEarned,
    required this.distanceCharge,
    required this.tip,
    required this.totalEarned,
    required this.earnedAt,
  });

  factory EarningTransaction.fromJson(Map<String, dynamic> json) {
    return EarningTransaction(
      id: json['id'] ?? '',
      driverId: json['driverId'] ?? '',
      bookingId: json['bookingId'] ?? '',
      baseFareEarned:
          double.tryParse(json['baseFareEarned']?.toString() ?? '0') ?? 0,
      distanceCharge:
          double.tryParse(json['distanceCharge']?.toString() ?? '0') ?? 0,
      tip: double.tryParse(json['tip']?.toString() ?? '0') ?? 0,
      totalEarned: double.tryParse(json['totalEarned']?.toString() ?? '0') ?? 0,
      earnedAt: json['earnedAt'] ?? '',
    );
  }

  String get formattedDate {
    final dateTime = DateTime.tryParse(earnedAt);
    if (dateTime == null) return 'N/A';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]}, ${dateTime.year}';
  }
}

enum EarningsPeriod {
  week('week', 'Week', 'earnings_period_weekly'),
  month('month', 'Month', 'earnings_period_monthly'),
  year('year', 'Year', 'earnings_period_yearly');

  /// API value — never translated.
  final String value;

  /// English label — kept for backward compatibility only.
  /// Prefer `labelKey.tr()` in UI code.
  final String label;

  /// Translation key — call `.tr()` at the call site.
  final String labelKey;

  const EarningsPeriod(this.value, this.label, this.labelKey);
}
