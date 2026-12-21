// lib/models/driver/profile_models.dart

class DriverProfile {
  final String id;
  final String driverCode;
  final String driverType;
  final String fullName;
  final String? email;
  final String mobile;
  final String? nationalIdNumber;
  final String? licenseNumber;
  final String? serviceTier;
  final String status;
  final String availabilityStatus;
  final int totalTrips;
  final double averageRating;
  final String? profilePhotoUrl;
  final String preferredLanguage;
  final int upcomingTripsCount;
  final CurrentVehicle? currentVehicle;

  DriverProfile({
    required this.id,
    required this.driverCode,
    required this.driverType,
    required this.fullName,
    this.email,
    required this.mobile,
    this.nationalIdNumber,
    this.licenseNumber,
    this.serviceTier,
    required this.status,
    required this.availabilityStatus,
    required this.totalTrips,
    required this.averageRating,
    this.profilePhotoUrl,
    required this.preferredLanguage,
    required this.upcomingTripsCount,
    this.currentVehicle,
  });

  factory DriverProfile.fromJson(Map<String, dynamic> json) {
    return DriverProfile(
      id: json['id'] ?? '',
      driverCode: json['driver_code'] ?? '',
      driverType: json['driver_type'] ?? 'marketplace',
      fullName: json['full_name'] ?? '',
      email: json['email'],
      mobile: json['mobile'] ?? '',
      nationalIdNumber: json['national_id_number'],
      licenseNumber: json['license_number'],
      serviceTier: json['service_tier'],
      status: json['status'] ?? 'active',
      availabilityStatus: json['availability_status'] ?? 'offline',
      totalTrips: json['total_trips'] ?? 0,
      averageRating: _parseDouble(json['average_rating']),
      profilePhotoUrl: json['profile_photo_url'],
      preferredLanguage: json['preferred_language'] ?? 'en',
      upcomingTripsCount: json['upcoming_trips_count'] ?? 0,
      currentVehicle: json['current_vehicle'] != null
          ? CurrentVehicle.fromJson(json['current_vehicle'])
          : null,
    );
  }
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_code': driverCode,
      'driver_type': driverType,
      'full_name': fullName,
      'email': email,
      'mobile': mobile,
      'national_id_number': nationalIdNumber,
      'license_number': licenseNumber,
      'service_tier': serviceTier,
      'status': status,
      'availability_status': availabilityStatus,
      'total_trips': totalTrips,
      'average_rating': averageRating,
      'profile_photo_url': profilePhotoUrl,
      'preferred_language': preferredLanguage,
      'upcoming_trips_count': upcomingTripsCount,
      'current_vehicle': currentVehicle?.toJson(),
    };
  }

  bool get isMarketplace => driverType == 'marketplace';
  bool get isEmployee => driverType == 'employee';
  bool get isOnline => availabilityStatus == 'online';
  bool get isActive => status == 'active';
}

class CurrentVehicle {
  final String id;
  final String make;
  final String model;
  final int? year;
  final String plateNumber;
  final String? color;
  final String? image;
  final String? category;
  final String? vehicleType;
  final String? registrationNumber;
  final String? insuranceNumber;
  final String status;

  CurrentVehicle({
    required this.id,
    required this.make,
    required this.model,
    this.year,
    this.image,
    required this.plateNumber,
    this.color,
    this.category,
    this.vehicleType,
    this.registrationNumber,
    this.insuranceNumber,
    required this.status,
  });

  factory CurrentVehicle.fromJson(Map<String, dynamic> json) {
    return CurrentVehicle(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'],
      image: json['image_url'],
      plateNumber: json['plate_number'] ?? '',
      color: json['color'] ?? '',
      category: json['category'],
      vehicleType: json['vehicle_type'],
      registrationNumber: json['registration_number'],
      insuranceNumber: json['insurance_number'],
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'image_url': image,
      'plate_number': plateNumber,
      'color': color,
      'category': category,
      'vehicle_type': vehicleType,
      'registration_number': registrationNumber,
      'insurance_number': insuranceNumber,
      'status': status,
    };
  }

  String get fullName => '$make $model';
}

class UpdateProfileRequest {
  final String? fullName;
  final String? email;
  final String? preferredLanguage;

  UpdateProfileRequest({this.fullName, this.email, this.preferredLanguage});

  Map<String, dynamic> toJson() {
    return {
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
    };
  }
}
