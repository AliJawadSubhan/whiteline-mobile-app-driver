// lib/models/b2b_contract.dart

class B2BContract {
  final String id;
  final String companyName;
  final String contractDuration; // e.g. "Yearly" / "Monthly"
  final String schedule; // e.g. "Mon, Tue, Wed"
  final String endDate; // formatted end date
  final String startDate; // formatted start date
  final String pickup;
  final String dropoff;
  final String vehicleType;
  final String companyLogoAsset;
  final String vehicleImageAsset;
  final bool isEnded;

  // New fields for the details screen
  final String pickupTime; // "08:30 AM"
  final String dropoffTime; // "08:30 AM"
  final String jobDuration; // "09:00 AM – 05:00 PM"
  final List<String> serviceDays; // ["Mon", "Tue", ...]
  final String rawScheduledDatetime;
  final String? rawScheduledEndDatetime;

  const B2BContract({
    required this.id,
    required this.companyName,
    required this.contractDuration,
    required this.schedule,
    required this.endDate,
    required this.startDate,
    required this.pickup,
    required this.dropoff,
    required this.vehicleType,
    required this.companyLogoAsset,
    required this.vehicleImageAsset,
    this.isEnded = false,
    this.pickupTime = '—',
    this.dropoffTime = '—',
    this.jobDuration = '—',
    this.serviceDays = const [],
    this.rawScheduledDatetime = '',
    this.rawScheduledEndDatetime,
  });
}
