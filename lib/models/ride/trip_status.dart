class TripStatusResponse {
  final String status;
  final String bookingId;

  TripStatusResponse({required this.status, required this.bookingId});

  factory TripStatusResponse.fromJson(Map<String, dynamic> json) {
    return TripStatusResponse(
      status: json['status'] ?? '',
      bookingId: json['booking_id'] ?? json['bookingId'] ?? '',
    );
  }
}

class TripCompletionResponse {
  final String message;
  final String bookingId;
  final String bookingNumber;
  final String completedAt;
  final String pickupAddress;
  final String dropoffAddress;
  final String? vehicleClass;
  final String? distanceKm;
  final int? durationMinutes;
  final double? earned;

  TripCompletionResponse({
    required this.message,
    required this.bookingId,
    required this.bookingNumber,
    required this.completedAt,
    required this.pickupAddress,
    required this.dropoffAddress,
    this.vehicleClass,
    this.distanceKm,
    this.durationMinutes,
    this.earned,
  });

  factory TripCompletionResponse.fromJson(Map<String, dynamic> json) {
    return TripCompletionResponse(
      message: json['message'] ?? '',
      bookingId: json['booking_id'] ?? json['bookingId'] ?? '',
      bookingNumber: json['booking_number'] ?? json['bookingNumber'] ?? '',
      completedAt: json['completed_at'] ?? json['completedAt'] ?? '',
      pickupAddress: json['pickup_address'] ?? json['pickupAddress'] ?? '',
      dropoffAddress: json['dropoff_address'] ?? json['dropoffAddress'] ?? '',
      vehicleClass: json['vehicle_class'] ?? json['vehicleClass'],
      distanceKm:
          json['distance_km']?.toString() ?? json['distanceKm']?.toString(),
      durationMinutes: json['duration_minutes'] ?? json['durationMinutes'],
      earned: json['earned'] != null
          ? double.tryParse(json['earned'].toString())
          : null,
    );
  }

  String get formattedDate {
    final dt = DateTime.tryParse(completedAt);
    if (dt == null) return 'N/A';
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
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  String get formattedTime {
    final dt = DateTime.tryParse(completedAt);
    if (dt == null) return 'N/A';
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final dh = h % 12 == 0 ? 12 : h % 12;
    return '${dh.toString().padLeft(2, '0')}:$m $period';
  }
}

class B2BRideStatusResponse {
  final bool success;
  final String? message;
  final String? status; // e.g. "started" / "stopped"
  final bool? isOngoing;

  const B2BRideStatusResponse({
    required this.success,
    this.message,
    this.status,
    this.isOngoing,
  });

  factory B2BRideStatusResponse.fromJson(Map<String, dynamic> json) {
    return B2BRideStatusResponse(
      success: json['success'] == true,
      message: json['message']?.toString(),
      status: json['data']?['status']?.toString() ?? json['status']?.toString(),
      isOngoing:
          json['data']?['is_ongoing'] as bool? ?? json['is_ongoing'] as bool?,
    );
  }
}
