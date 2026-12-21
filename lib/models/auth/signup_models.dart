// lib/models/driver/driver_models.dart
class DriverSummary {
  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final String? driverCode;
  final String? status;

  DriverSummary({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email,
    this.driverCode,
    this.status,
  });

  factory DriverSummary.fromJson(Map<String, dynamic> json) {
    return DriverSummary(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      driverCode: json['driver_code'],
      status: json['status'],
    );
  }
}

class SignupRequest {
  final String fullName;
  final String? email;
  final String nationalIdNumber;
  final String? nationalIdExpiry;
  final String licenseNumber;
  final String? licenseExpiry;
  final String? vehicleClassId;
  final String? vehicleMake;
  final String? vehicleModel;
  final String? vehicleYear;
  final String? vehicleColor;
  final String? plateNumber;
  final String? registrationNumber;
  final String? insuranceType;
  final String? insuranceNumber;

  SignupRequest({
    required this.fullName,
    this.email,
    required this.nationalIdNumber,
    this.nationalIdExpiry,
    required this.licenseNumber,
    this.licenseExpiry,
    this.vehicleClassId,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleColor,
    this.plateNumber,
    this.registrationNumber,
    this.insuranceType,
    this.insuranceNumber,
  });

  Map<String, String> toMap() => {
    'full_name': fullName,
    if (email != null) 'email': email!,
    'national_id_number': nationalIdNumber,
    if (nationalIdExpiry != null) 'national_id_expiry': nationalIdExpiry!,
    'license_number': licenseNumber,
    if (licenseExpiry != null) 'license_expiry': licenseExpiry!,
    'vehicle_class_id': vehicleClassId ?? "",
    if (vehicleMake != null) 'vehicle_make': vehicleMake!,
    if (vehicleModel != null) 'vehicle_model': vehicleModel!,
    if (vehicleYear != null) 'vehicle_year': vehicleYear!,
    if (vehicleColor != null) 'vehicle_color': vehicleColor!,
    if (plateNumber != null) 'plate_number': plateNumber!,
    if (registrationNumber != null) 'registration_number': registrationNumber!,
    if (insuranceType != null) 'insurance_type': insuranceType!,
    if (insuranceNumber != null) 'insurance_number': insuranceNumber!,
  };
}

class SignupResponse {
  final String signupRequestId;
  final String status;
  final String submittedAt;
  final String message;

  SignupResponse({
    required this.signupRequestId,
    required this.status,
    required this.submittedAt,
    required this.message,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      signupRequestId: json['signup_request_id'] ?? '',
      status: json['status'] ?? 'pending',
      submittedAt: json['submitted_at'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

class SignupStatusResponse {
  final String signupRequestId;
  final String status;
  final String submittedAt;
  final String? reviewedAt;
  final String? rejectionReason;
  final List<String> rejectedDocuments;
  final List<UploadedDocument> uploadedDocuments;
  final String? driverCode;
  final String? fullName;
  final String? phone;

  SignupStatusResponse({
    required this.signupRequestId,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.rejectionReason,
    required this.rejectedDocuments,
    required this.uploadedDocuments,
    this.driverCode,
    this.fullName,
    this.phone,
  });

  factory SignupStatusResponse.fromJson(Map<String, dynamic> json) {
    return SignupStatusResponse(
      signupRequestId: json['signup_request_id'] ?? '',
      status: json['status'] ?? 'pending',
      submittedAt: json['submitted_at'] ?? '',
      reviewedAt: json['reviewed_at'],
      rejectionReason: json['rejection_reason'],
      rejectedDocuments: List<String>.from(json['rejected_documents'] ?? []),
      uploadedDocuments:
          (json['uploaded_documents'] as List?)
              ?.map((e) => UploadedDocument.fromJson(e))
              .toList() ??
          [],
      driverCode: json['driver_code'],
      fullName: json['full_name'],
      phone: json['phone'],
    );
  }

  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';
  bool get isApproved => status == 'approved';
}

class UploadedDocument {
  final String key;
  final String url;
  final bool uploaded;

  UploadedDocument({
    required this.key,
    required this.url,
    required this.uploaded,
  });

  factory UploadedDocument.fromJson(Map<String, dynamic> json) {
    return UploadedDocument(
      key: json['key'] ?? '',
      url: json['url'] ?? '',
      uploaded: json['uploaded'] ?? false,
    );
  }
}
