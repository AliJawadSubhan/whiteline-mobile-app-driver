// lib/models/ride/ride_models.dart (add these classes)

class TripDetail {
  final String id;
  final String bookingNumber;
  final String bookingType;
  final String serviceType;
  final String status;
  final String scheduledDatetime;
  final String pickupAddress;
  final String? pickupLat;
  final String? pickupLng;
  final String dropoffAddress;
  final String? dropoffLat;
  final String? dropoffLng;
  final String? terminal;
  final String? flightNumber;
  final String? distanceKm;
  final int? durationMinutes;
  final String? driverAcceptedAt;
  final String? driverArrivedAt;
  final String? tripStartedAt;
  final String? tripCompletedAt;
  final Passenger? passenger;
  final String? passengerNote;
  final String? companyName;
  final String? driverPayout;
  final String? vehicleClassName;
  final bool isOngoing;

  TripDetail({
    required this.id,
    required this.bookingNumber,
    required this.bookingType,
    required this.serviceType,
    required this.status,
    required this.scheduledDatetime,
    required this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    required this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
    this.terminal,
    this.flightNumber,
    this.distanceKm,
    this.durationMinutes,
    this.driverAcceptedAt,
    this.driverArrivedAt,
    this.tripStartedAt,
    this.tripCompletedAt,
    this.passenger,
    this.passengerNote,
    this.companyName,
    this.driverPayout,
    this.vehicleClassName,
    this.isOngoing = false,
  });

  factory TripDetail.fromJson(Map<String, dynamic> json) {
    return TripDetail(
      id: json['id'] ?? '',
      bookingNumber: json['bookingNumber'] ?? json['booking_number'] ?? '',
      bookingType: json['bookingType'] ?? json['booking_type'] ?? '',
      serviceType: json['serviceType'] ?? json['service_type'] ?? '',
      status: json['status'] ?? '',
      scheduledDatetime:
          json['scheduledDatetime'] ?? json['scheduled_datetime'] ?? '',
      pickupAddress: json['pickupAddress'] ?? json['pickup_address'] ?? '',
      pickupLat:
          json['pickupLat']?.toString() ?? json['pickup_lat']?.toString(),
      pickupLng:
          json['pickupLng']?.toString() ?? json['pickup_lng']?.toString(),
      dropoffAddress: json['dropoffAddress'] ?? json['dropoff_address'] ?? '',
      dropoffLat:
          json['dropoffLat']?.toString() ?? json['dropoff_lat']?.toString(),
      dropoffLng:
          json['dropoffLng']?.toString() ?? json['dropoff_lng']?.toString(),
      terminal: json['terminal'],
      flightNumber: json['flightNumber'] ?? json['flight_number'],
      distanceKm:
          json['distanceKm']?.toString() ?? json['distance_km']?.toString(),
      durationMinutes: json['durationMinutes'] ?? json['duration_minutes'],
      driverAcceptedAt: json['driverAcceptedAt'] ?? json['driver_accepted_at'],
      driverArrivedAt: json['driverArrivedAt'] ?? json['driver_arrived_at'],
      tripStartedAt: json['tripStartedAt'] ?? json['trip_started_at'],
      tripCompletedAt: json['tripCompletedAt'] ?? json['trip_completed_at'],
      passenger: json['passenger'] != null
          ? Passenger.fromJson(json['passenger'])
          : null,
      passengerNote: json['passenger_note'] ?? json['passengerNote'],
      companyName: json['company_name'] ?? json['companyName'],
      driverPayout:
          json['driver_payout']?.toString() ?? json['driverPayout']?.toString(),
      isOngoing: json['is_ongoing'] == true,
      vehicleClassName: json['vehicleClass']['className'] ?? "",
    );
  }

  bool get isB2C => bookingType == 'b2c';
  bool get isB2B => bookingType == 'b2b';
  bool get isAssigned => status == 'assigned';
  bool get isEnRoute => status == 'en_route';
  bool get isArrived => status == 'arrived';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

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

  String get formattedTime {
    final dateTime = DateTime.tryParse(scheduledDatetime);
    if (dateTime == null) return 'N/A';
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '${displayHour.toString().padLeft(2, '0')}:$minute $period';
  }
}

class Passenger {
  final String fullName;
  final String phone;
  final String? profilePhotoUrl;

  Passenger({
    required this.fullName,
    required this.phone,
    this.profilePhotoUrl,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) {
    return Passenger(
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      profilePhotoUrl: json['profile_photo_url'] ?? json['profilePhotoUrl'],
    );
  }
}

class AcceptTripResponse {
  final String status;
  final String bookingId;

  AcceptTripResponse({required this.status, required this.bookingId});

  factory AcceptTripResponse.fromJson(Map<String, dynamic> json) {
    return AcceptTripResponse(
      status: json['status'] ?? '',
      bookingId: json['booking_id'] ?? json['bookingId'] ?? '',
    );
  }
}

class RejectTripResponse {
  final String message;
  final String bookingId;

  RejectTripResponse({required this.message, required this.bookingId});

  factory RejectTripResponse.fromJson(Map<String, dynamic> json) {
    return RejectTripResponse(
      message: json['message'] ?? '',
      bookingId: json['booking_id'] ?? json['bookingId'] ?? '',
    );
  }
}

class RejectTripRequest {
  final String? reason;

  RejectTripRequest({this.reason});

  Map<String, dynamic> toJson() => {
    if (reason != null && reason!.isNotEmpty) 'reason': reason,
  };
}
