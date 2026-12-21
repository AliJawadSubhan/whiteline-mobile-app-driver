import 'package:customerapp/models/driver/dashboard_models.dart';

class HelperFunctions {
  static String formatServiceDays(List<String> days) {
    if (days.isEmpty) return 'Daily Staff Shuttle';

    const order = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sorted = [...days]
      ..sort((a, b) => order.indexOf(a).compareTo(order.indexOf(b)));

    // Check if consecutive
    final indices = sorted.map((d) => order.indexOf(d)).toList();
    final isConsecutive = List.generate(
      indices.length - 1,
      (i) => indices[i + 1] - indices[i] == 1,
    ).every((v) => v);

    if (isConsecutive && sorted.length > 2) {
      return '${sorted.first} – ${sorted.last}';
    }
    return sorted.join(', ');
  }

  static String formatContractDuration(LatestRide ride) {
    final start = DateTime.tryParse(ride.scheduledDatetime);
    final endRaw = ride.scheduledEndDatetime;
    final end = endRaw != null ? DateTime.tryParse(endRaw) : null;

    if (start == null && end == null) return '—';
    if (start != null && end == null) return formatShortDate(start);
    if (start == null && end != null) return formatShortDate(end);

    return '${formatShortDate(start!)} - ${formatShortDate(end!)}';
  }

  static String formatShortDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = (date.year % 100).toString().padLeft(2, '0');
    return '$d-$m-$y';
  }

  static String formatSubmittedDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return 'N/A';

    final dateTime = DateTime.tryParse(rawDate);
    if (dateTime == null) return 'N/A';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }
}
