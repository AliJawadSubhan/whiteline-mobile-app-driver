class SupportInfo {
  final String supportPhone;
  final String whatsappNumber;
  final String supportEmail;
  final String officeAddress;

  const SupportInfo({
    required this.supportPhone,
    required this.whatsappNumber,
    required this.supportEmail,
    required this.officeAddress,
  });

  /// Fallback used when the API is unreachable. Keep these in sync with
  /// whatever the backend returns so the UX is seamless.
  static const SupportInfo fallback = SupportInfo(
    supportPhone: '+966 11 000 0000',
    whatsappNumber: '+966 50 000 0000',
    supportEmail: 'support@whiteline.sa',
    officeAddress: 'King Fahd Road, Riyadh, Saudi Arabia',
  );

  factory SupportInfo.fromJson(Map<String, dynamic> json) {
    return SupportInfo(
      supportPhone: (json['support_phone'] ?? '').toString(),
      whatsappNumber: (json['whatsapp_number'] ?? '').toString(),
      supportEmail: (json['support_email'] ?? '').toString(),
      officeAddress: (json['office_address'] ?? '').toString(),
    );
  }

  static String _sanitize(String input) {
    final trimmed = input.trim();
    final hasPlus = trimmed.startsWith('+');
    final digits = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    return hasPlus ? '+$digits' : digits;
  }

  String get dialerPhone => _sanitize(supportPhone);
  String get whatsappDigits => _sanitize(whatsappNumber).replaceAll('+', '');

  static String sanitize(String input) => _sanitize(input);
}
