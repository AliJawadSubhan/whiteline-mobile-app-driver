// lib/models/driver/dashboard_models.dart

import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/utils/HelperFunctions.dart';

class DriverDashboardResponse {
  final DriverInfo driver;
  final DashboardStats stats;
  final Map<String, PeriodStat> periodStats;
  final LatestRide? latestB2cRide;
  final LatestRide? latestB2bRide;
  final AssignedVehicle? assignedVehicle;
  final EarningsSummary? earnings;
  final int unreadNotifications;

  DriverDashboardResponse({
    required this.driver,
    required this.stats,
    required this.periodStats,
    this.latestB2cRide,
    this.latestB2bRide,
    this.assignedVehicle,
    this.earnings,
    required this.unreadNotifications,
  });

  factory DriverDashboardResponse.fromJson(Map<String, dynamic> json) {
    final rawStats = json['period_stats'] as Map<String, dynamic>? ?? {};
    final stats = <String, PeriodStat>{};
    rawStats.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        stats[key] = PeriodStat.fromJson(value);
      }
    });
    return DriverDashboardResponse(
      driver: DriverInfo.fromJson(json['driver'] ?? {}),
      stats: DashboardStats.fromJson(json['stats'] ?? {}),
      periodStats: stats, // ← new

      latestB2cRide: json['latest_b2c_ride'] != null
          ? LatestRide.fromJson(json['latest_b2c_ride'])
          : null,
      latestB2bRide: json['latest_b2b_ride'] != null
          ? LatestRide.fromJson(json['latest_b2b_ride'])
          : null,
      assignedVehicle: json['assigned_vehicle'] != null
          ? AssignedVehicle.fromJson(json['assigned_vehicle'])
          : null,
      earnings: json['earnings'] != null
          ? EarningsSummary.fromJson(json['earnings'])
          : null,
      unreadNotifications: json['unread_notifications'] ?? 0,
    );
  }
  PeriodStat? get today => periodStats['today'];
  PeriodStat? get week => periodStats['week'];
  PeriodStat? get month => periodStats['month'];
  PeriodStat? get year => periodStats['year'];
  PeriodStat? get total => periodStats['total'];

  bool get isMarketplaceDriver => driver.driverType == 'marketplace';
  bool get isEmployeeDriver => driver.driverType == 'employee';
  bool get hasAssignedVehicle => assignedVehicle != null;

  DriverDashboardResponse copyWith({
    DriverInfo? driver,
    DashboardStats? stats,
    Map<String, PeriodStat>? periodStats,
    LatestRide? latestB2cRide,
    LatestRide? latestB2bRide,
    AssignedVehicle? assignedVehicle,
    EarningsSummary? earnings,
    int? unreadNotifications,
  }) {
    return DriverDashboardResponse(
      driver: driver ?? this.driver,
      stats: stats ?? this.stats,
      periodStats: periodStats ?? this.periodStats,
      latestB2cRide: latestB2cRide ?? this.latestB2cRide,
      latestB2bRide: latestB2bRide ?? this.latestB2bRide,
      assignedVehicle: assignedVehicle ?? this.assignedVehicle,
      earnings: earnings ?? this.earnings,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }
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

class DriverInfo {
  final String id;
  final String driverCode;
  final String fullName;
  final String driverType;
  final String? serviceTier;
  final String availabilityStatus;
  final String? profilePhotoUrl;
  final double? averageRating;

  DriverInfo({
    required this.id,
    required this.driverCode,
    required this.fullName,
    required this.driverType,
    this.serviceTier,
    required this.availabilityStatus,
    this.profilePhotoUrl,
    this.averageRating,
  });

  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      id: json['id'] ?? '',
      driverCode: json['driver_code'] ?? '',
      fullName: json['full_name'] ?? '',
      driverType: json['driver_type'] ?? 'marketplace',
      serviceTier: json['service_tier'],
      availabilityStatus: json['availability_status'] ?? 'offline',
      profilePhotoUrl: json['profile_photo_url'],
      averageRating: double.tryParse(json['average_rating'] ?? "0.0"),
    );
  }

  bool get isOnline =>
      availabilityStatus == 'online' || availabilityStatus == 'on_trip';
  bool get isOffline => availabilityStatus == 'offline';

  DriverInfo copyWith({
    String? id,
    String? driverCode,
    String? fullName,
    String? driverType,
    String? serviceTier,
    String? availabilityStatus,
    String? profilePhotoUrl,
    double? averageRating,
  }) {
    return DriverInfo(
      id: id ?? this.id,
      driverCode: driverCode ?? this.driverCode,
      fullName: fullName ?? this.fullName,
      driverType: driverType ?? this.driverType,
      serviceTier: serviceTier ?? this.serviceTier,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      averageRating: averageRating ?? this.averageRating,
    );
  }
}

class DashboardStats {
  final int assignedRides;
  final int completedRides;
  final int newRides;

  DashboardStats({
    required this.assignedRides,
    required this.completedRides,
    required this.newRides,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      assignedRides: json['assigned_rides'] ?? 0,
      completedRides: json['completed_rides'] ?? 0,
      newRides: json['new_rides'] ?? 0,
    );
  }
}

class LatestRide {
  final String id;
  final String bookingNumber;
  final String bookingType;
  final String serviceType;
  final String status;
  final String scheduledDatetime;
  final String pickupAddress;
  final String dropoffAddress;
  final String? distanceKm;
  final int? durationMinutes;
  final String? vehicleClass;
  final String? companyName;
  final List<String> serviceDays;
  final String? scheduledEndDatetime;

  LatestRide({
    required this.id,
    required this.bookingNumber,
    required this.bookingType,
    required this.serviceType,
    required this.status,
    required this.scheduledDatetime,
    required this.pickupAddress,
    required this.dropoffAddress,
    this.distanceKm,
    this.durationMinutes,
    this.vehicleClass,
    this.companyName,
    this.serviceDays = const [],
    this.scheduledEndDatetime,
  });

  factory LatestRide.fromJson(Map<String, dynamic> json) {
    return LatestRide(
      id: json['id'] ?? '',
      bookingNumber: json['booking_number'] ?? '',
      bookingType: json['booking_type'] ?? '',
      serviceType: json['service_type'] ?? '',
      status: json['status'] ?? '',
      scheduledDatetime: json['scheduled_datetime'] ?? '',
      pickupAddress: json['pickup_address'] ?? '',
      dropoffAddress: json['dropoff_address'] ?? '',
      distanceKm: json['distance_km']?.toString(),
      durationMinutes: json['duration_minutes'],
      vehicleClass: json['vehicle_class'],
      companyName: json['company_name'],
      serviceDays:
          (json['service_days'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      scheduledEndDatetime: json['scheduled_end_datetime'],
    );
  }

  bool get isB2C => bookingType == 'b2c';
  bool get isB2B => bookingType == 'b2b';

  B2BContract toB2BContract() {
    return B2BContract(
      id: id,
      companyName: companyName ?? 'Company',
      contractDuration: _deriveContractDuration(this),
      schedule: HelperFunctions.formatServiceDays(serviceDays),
      endDate: scheduledEndDatetime != null
          ? _formatShortDate(scheduledEndDatetime)
          : '',
      startDate: _formatShortDate(scheduledDatetime),
      pickup: pickupAddress,
      dropoff: dropoffAddress,
      vehicleType: vehicleClass ?? 'Executive',
      companyLogoAsset: 'assets/images/almarai_logo.png',
      vehicleImageAsset: 'assets/images/sedan_car.png',
      isEnded:
          status == 'completed' || status == 'ended' || status == 'cancelled',
      pickupTime: _formatTimeFromIso(scheduledDatetime),
      dropoffTime: _formatTimeFromIso(
        scheduledEndDatetime ?? scheduledDatetime,
      ),
      jobDuration: _deriveJobDuration(this),
      serviceDays: serviceDays,
      rawScheduledDatetime: scheduledDatetime,
      rawScheduledEndDatetime: scheduledEndDatetime,
    );
  }
}

String _deriveContractDuration(LatestRide ride) {
  final start = DateTime.tryParse(ride.scheduledDatetime);
  final end = ride.scheduledEndDatetime != null
      ? DateTime.tryParse(ride.scheduledEndDatetime!)
      : null;
  if (start == null || end == null) return 'Contract';
  final days = end.difference(start).inDays;
  if (days >= 300) return 'Yearly';
  if (days >= 25) return 'Monthly';
  if (days >= 6) return 'Weekly';
  return 'Daily';
}

String _deriveJobDuration(LatestRide ride) {
  // If backend ever provides shift start/end, use them. Otherwise fall
  // back to scheduled start + durationMinutes.
  final start = DateTime.tryParse(ride.scheduledDatetime);
  if (start == null) return '—';
  final mins = ride.durationMinutes ?? 0;
  final end = start.add(Duration(minutes: mins));
  return '${_formatTime(start)} – ${_formatTime(end)}';
}

String _formatTime(DateTime dt) {
  final hour = dt.hour;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '${displayHour.toString().padLeft(2, '0')}:$minute $period';
}

String _formatTimeFromIso(String iso) {
  // Handle backend "T24:xx" quirk
  final normalized = iso.replaceFirstMapped(RegExp(r'T24:'), (_) => 'T00:');
  final dt = DateTime.tryParse(normalized);
  return dt == null ? '—' : _formatTime(dt);
}

String _formatShortDate(String? iso) {
  if (iso == null || iso.isEmpty) return '—';

  // Strip time component — handle both "T" and space separators
  final datePart = iso.split(RegExp(r'[T ]')).first;
  final parts = datePart.split('-');
  if (parts.length != 3) return '—';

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

  final month = int.tryParse(parts[1]);
  if (month == null || month < 1 || month > 12) return '—';

  return '${months[month - 1]} ${parts[2]}, ${parts[0]}';
}

class AssignedVehicle {
  final String id;
  final String make;
  final String model;
  final int? year;
  final String plateNumber;
  final String color;
  final String? category;
  final String? vehicleType;
  final String? registrationNumber;
  final String? insuranceType;
  final String? insuranceNumber;
  final String status;

  AssignedVehicle({
    required this.id,
    required this.make,
    required this.model,
    this.year,
    required this.plateNumber,
    required this.color,
    this.category,
    this.vehicleType,
    this.registrationNumber,
    this.insuranceType,
    this.insuranceNumber,
    required this.status,
  });

  factory AssignedVehicle.fromJson(Map<String, dynamic> json) {
    return AssignedVehicle(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'],
      plateNumber: json['plate_number'] ?? '',
      color: json['color'] ?? '',
      category: json['category'],
      vehicleType: json['vehicle_type'],
      registrationNumber: json['registration_number'],
      insuranceType: json['insurance_type'],
      insuranceNumber: json['insurance_number'],
      status: json['status'] ?? 'active',
    );
  }

  String get fullName => '$make $model';
}

class EarningsSummary {
  final double totalEarnings;
  final int totalTrips;
  final double periodEarnings;
  final List<EarningChartPoint> chart;

  EarningsSummary({
    required this.totalEarnings,
    required this.totalTrips,
    required this.periodEarnings,
    required this.chart,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      totalEarnings: (json['total_earnings'] ?? 0).toDouble(),
      totalTrips: json['total_trips'] ?? 0,
      periodEarnings: (json['period_earnings'] ?? 0).toDouble(),
      chart:
          (json['chart'] as List?)
              ?.map((e) => EarningChartPoint.fromJson(e))
              .toList() ??
          [],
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
