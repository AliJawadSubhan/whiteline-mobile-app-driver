// lib/models/ride/ride_models.dart

import 'package:customerapp/models/b2b_contract.dart';
import 'package:customerapp/utils/HelperFunctions.dart';

class RideItem {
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
  final List<String>? serviceDays;
  final String? scheduledEndDatetime;

  RideItem({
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
    this.serviceDays,
    this.scheduledEndDatetime,
  });

  factory RideItem.fromJson(Map<String, dynamic> json) {
    return RideItem(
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
      serviceDays: json['service_days'] != null
          ? List<String>.from(json['service_days'])
          : null,
      scheduledEndDatetime: json['scheduled_end_datetime'],
    );
  }

  bool get isB2C => bookingType == 'b2c';
  bool get isB2B => bookingType == 'b2b';
  bool get isNew => status == 'assigned' || status == 'new';
  bool get isAccepted => status == 'accepted' || status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isEnded => status == 'ended';

  // Formatted date like "22 June 2026"
  String get formattedDate {
    final dateTime = DateTime.tryParse(scheduledDatetime);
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
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  // Formatted time like "09:00 AM"
  String get formattedTime {
    final dateTime = DateTime.tryParse(scheduledDatetime);
    if (dateTime == null) return 'N/A';
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${displayHour.toString().padLeft(2, '0')}:$minute $period';
  }

  // ═══════════════════════════════════════════════════════════════════════
  // Convert this ride into a B2BContract for the details screen.
  // ═══════════════════════════════════════════════════════════════════════
  B2BContract toB2BContract() {
    final days = serviceDays ?? const <String>[];
    return B2BContract(
      id: id,
      companyName: companyName ?? 'Company',
      contractDuration: _deriveContractDuration(this),
      schedule: HelperFunctions.formatServiceDays(days),
      endDate: _formatShortDate(scheduledEndDatetime),
      startDate: _formatShortDate(scheduledDatetime),
      pickup: pickupAddress,
      dropoff: dropoffAddress,
      vehicleType: vehicleClass ?? 'Executive',
      companyLogoAsset: 'assets/images/almarai_logo.png',
      vehicleImageAsset: 'assets/images/sedan_car.png',
      isEnded: isCompleted || isEnded || isCancelled,
      pickupTime: _formatTimeFromIso(scheduledDatetime),
      dropoffTime: _formatTimeFromIso(
        scheduledEndDatetime ?? scheduledDatetime,
      ),
      jobDuration: _deriveJobDuration(this),
      serviceDays: days,
      rawScheduledDatetime: scheduledDatetime,
      rawScheduledEndDatetime: scheduledEndDatetime,
    );
  }
}

String _deriveContractDuration(RideItem ride) {
  final start = _safeParse(ride.scheduledDatetime);
  final end = _safeParse(ride.scheduledEndDatetime);
  if (start == null || end == null) return 'Contract';
  final days = end.difference(start).inDays;
  if (days >= 300) return 'Yearly';
  if (days >= 25) return 'Monthly';
  if (days >= 6) return 'Weekly';
  return 'Daily';
}

String _deriveJobDuration(RideItem ride) {
  final start = _safeParse(ride.scheduledDatetime);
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
  final dt = _safeParse(iso);
  return dt == null ? '—' : _formatTime(dt);
}

/// Handles the backend quirk where hours can be "24" (e.g. `T24:01:00`),
/// which `DateTime.tryParse` rejects.
DateTime? _safeParse(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  final normalized = iso.replaceFirstMapped(RegExp(r'T24:'), (_) => 'T00:');
  return DateTime.tryParse(normalized);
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

class RidesResponse {
  final List<RideItem> items;
  final int total;
  final int page;
  final int limit;

  RidesResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory RidesResponse.fromJson(Map<String, dynamic> json) {
    return RidesResponse(
      items:
          (json['items'] as List?)?.map((e) => RideItem.fromJson(e)).toList() ??
          [],
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
    );
  }

  bool get hasMore => (page * limit) < total;
}

// Tab types for rides
enum RidesTab {
  newRides('new'),
  accepted('accepted'),
  completed('completed'),
  cancelled('cancelled');

  final String value;
  const RidesTab(this.value);
}

enum BookingType {
  b2c('b2c'),
  b2b('b2b');

  final String value;
  const BookingType(this.value);
}
