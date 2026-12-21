class Vehicle {
  final String id;
  final String make;
  final String model;
  final int year;
  final String plateNumber;
  final String? color;
  final String? category;
  final String status;
  final String? vehicleFrontPhotoUrl;
  final String? vehicleRearPhotoUrl;

  Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.plateNumber,
    this.color,
    this.category,
    required this.status,
    this.vehicleFrontPhotoUrl,
    this.vehicleRearPhotoUrl,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] ?? 0,
      plateNumber: json['plate_number'] ?? '',
      color: json['color'],
      category: json['category'],
      status: json['status'] ?? '',
      vehicleFrontPhotoUrl: json['vehicle_front_photo_url'],
      vehicleRearPhotoUrl: json['vehicle_rear_photo_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'plate_number': plateNumber,
      'color': color,
      'category': category,
      'status': status,
      'vehicle_front_photo_url': vehicleFrontPhotoUrl,
      'vehicle_rear_photo_url': vehicleRearPhotoUrl,
    };
  }

  // Helper getter for display name
  String get displayName => '$make $model';
}
