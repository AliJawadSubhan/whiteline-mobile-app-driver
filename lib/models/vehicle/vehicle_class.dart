class VehicleClass {
  final String id;
  final String className;
  final String? description;
  final int passengerCapacity;
  final int luggageCapacity;
  final String? exampleModels;
  final double baseFare;
  final double perKmRate;
  final double perMinuteRate;
  final double hourlyRate;
  final double halfDayRate;
  final double fullDayRate;
  final double cityToCityRate;
  final double serviceFee;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  VehicleClass({
    required this.id,
    required this.className,
    this.description,
    required this.passengerCapacity,
    required this.luggageCapacity,
    this.exampleModels,
    required this.baseFare,
    required this.perKmRate,
    required this.perMinuteRate,
    required this.hourlyRate,
    required this.halfDayRate,
    required this.fullDayRate,
    required this.cityToCityRate,
    required this.serviceFee,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VehicleClass.fromJson(Map<String, dynamic> json) {
    return VehicleClass(
      id: json['id'] ?? '',
      className: json['className'] ?? '',
      description: json['description'],
      passengerCapacity: json['passengerCapacity'] ?? 0,
      luggageCapacity: json['luggageCapacity'] ?? 0,
      exampleModels: json['exampleModels'],
      baseFare: double.tryParse(json['baseFare']?.toString() ?? '0') ?? 0,
      perKmRate: double.tryParse(json['perKmRate']?.toString() ?? '0') ?? 0,
      perMinuteRate:
          double.tryParse(json['perMinuteRate']?.toString() ?? '0') ?? 0,
      hourlyRate: double.tryParse(json['hourlyRate']?.toString() ?? '0') ?? 0,
      halfDayRate: double.tryParse(json['halfDayRate']?.toString() ?? '0') ?? 0,
      fullDayRate: double.tryParse(json['fullDayRate']?.toString() ?? '0') ?? 0,
      cityToCityRate:
          double.tryParse(json['cityToCityRate']?.toString() ?? '0') ?? 0,
      serviceFee: double.tryParse(json['serviceFee']?.toString() ?? '0') ?? 0,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  // Helper getter for display name (for backward compatibility)
  String get name => className;

  // Helper getter for description with fallback
  String get displayDescription => description ?? 'No description available';
}
