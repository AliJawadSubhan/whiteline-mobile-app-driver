// lib/models/auth/auth_models.dart
class SendOtpRequest {
  final String mobile;

  SendOtpRequest({required this.mobile});

  Map<String, dynamic> toJson() => {'mobile': mobile};
}

class SendOtpResponse {
  final bool success;
  final String message;
  final String? referenceId;

  SendOtpResponse({
    required this.success,
    required this.message,
    this.referenceId,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      referenceId: json['data']?['reference_id'],
    );
  }
}

class VerifyOtpRequest {
  final String mobile;
  final String otpCode;
  final String purpose;
  final String? fcmToken;

  VerifyOtpRequest({
    required this.mobile,
    required this.otpCode,
    required this.purpose,
    this.fcmToken,
  });

  Map<String, dynamic> toJson() => {
    'mobile': mobile,
    'otp_code': otpCode,
    'purpose': purpose,
    if (fcmToken != null) 'fcm_token': fcmToken,
  };
}

class DriverVerifyOtpResponse {
  final String accessToken;
  final String? refreshToken;
  final bool isRegistered;
  final String? registrationStatus;
  final String? signupRequestId;
  final String? message;
  final String? userId;
  final String? driverType; // 'marketplace' or 'employee'
  final DriverProfileData? driver;

  DriverVerifyOtpResponse({
    required this.accessToken,
    this.refreshToken,
    required this.isRegistered,
    this.registrationStatus,
    this.signupRequestId,
    this.message,
    this.userId,
    this.driverType,
    this.driver,
  });

  factory DriverVerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return DriverVerifyOtpResponse(
      accessToken: data['access_token'] ?? '',
      refreshToken: data['refresh_token'],
      isRegistered: data['is_registered'] ?? false,
      registrationStatus: data['registration_status'],
      signupRequestId: data['signup_request_id'],
      message: data['message'],
      userId: data['user_id'],
      driverType: data['driver_type'],
      driver: data['driver'] != null
          ? DriverProfileData.fromJson(data['driver'])
          : null,
    );
  }

  bool get isNewDriver => !isRegistered;
  bool get isPending => registrationStatus == 'pending';
  bool get isRejected => registrationStatus == 'rejected';
  bool get isApproved => registrationStatus == 'approved';

  /// True if driver_type == 'marketplace'
  bool get isMarketplaceDriver => driverType == 'marketplace';

  /// True if driver_type == 'employee'
  bool get isEmployeeDriver => driverType == 'employee';
}

/// Full driver profile data from verify-otp / dashboard response
class DriverProfileData {
  final String id;
  final String driverCode;
  final String driverType;
  final String fullName;
  final String? email;
  final String phone;
  final String? nationalIdNumber;
  final String? licenseNumber;
  final String? serviceTier;
  final String status;
  final String availabilityStatus;
  final String? profilePhotoUrl;
  final double? averageRating;
  final int? totalTrips;
  final String? preferredLanguage;
  final VehicleData? currentVehicle;

  DriverProfileData({
    required this.id,
    required this.driverCode,
    required this.driverType,
    required this.fullName,
    this.email,
    required this.phone,
    this.nationalIdNumber,
    this.licenseNumber,
    this.serviceTier,
    required this.status,
    required this.availabilityStatus,
    this.profilePhotoUrl,
    this.averageRating,
    this.totalTrips,
    this.preferredLanguage,
    this.currentVehicle,
  });

  factory DriverProfileData.fromJson(Map<String, dynamic> json) {
    return DriverProfileData(
      id: json['id'] ?? '',
      driverCode: json['driver_code'] ?? '',
      driverType: json['driver_type'] ?? 'marketplace',
      fullName: json['full_name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? '',
      nationalIdNumber: json['national_id_number'],
      licenseNumber: json['license_number'],
      serviceTier: json['service_tier'],
      status: json['status'] ?? 'active',
      availabilityStatus: json['availability_status'] ?? 'offline',
      profilePhotoUrl: json['profile_photo_url'],
      averageRating: json['average_rating'] != null
          ? double.tryParse(json['average_rating'].toString())
          : null,
      totalTrips: json['total_trips'],
      preferredLanguage: json['preferred_language'],
      currentVehicle: json['current_vehicle'] != null
          ? VehicleData.fromJson(json['current_vehicle'])
          : null,
    );
  }

  bool get isMarketplace => driverType == 'marketplace';
  bool get isEmployee => driverType == 'employee';
  bool get isOnline => availabilityStatus == 'online';
}

/// Vehicle data nested in driver response
class VehicleData {
  final String id;
  final String make;
  final String model;
  final int? year;
  final String plateNumber;
  final String? color;
  final String? vehicleType;
  final String? registrationNumber;
  final String? insuranceType;
  final String? insuranceNumber;

  VehicleData({
    required this.id,
    required this.make,
    required this.model,
    this.year,
    required this.plateNumber,
    this.color,
    this.vehicleType,
    this.registrationNumber,
    this.insuranceType,
    this.insuranceNumber,
  });

  factory VehicleData.fromJson(Map<String, dynamic> json) {
    return VehicleData(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'],
      plateNumber: json['plate_number'] ?? '',
      color: json['color'],
      vehicleType: json['vehicle_type'],
      registrationNumber: json['registration_number'],
      insuranceType: json['insurance_type'],
      insuranceNumber: json['insurance_number'],
    );
  }

  String get fullName => '$make $model'.trim();
}
