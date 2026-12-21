// lib/models/notification/notification_models.dart

import 'package:easy_localization/easy_localization.dart';

class NotificationResponse {
  final List<DriverNotification> items;
  final int total;
  final int unread;
  final int page;
  final int limit;

  NotificationResponse({
    required this.items,
    required this.total,
    required this.unread,
    required this.page,
    required this.limit,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      items:
          (json['items'] as List?)
              ?.map((e) => DriverNotification.fromJson(e))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      unread: json['unread'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
    );
  }

  bool get hasMore => (page * limit) < total;
}

class DriverNotification {
  final String id;
  final String notificationType;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final String? bookingId;
  final bool isRead;
  final String createdAt;

  DriverNotification({
    required this.id,
    required this.notificationType,
    required this.title,
    required this.body,
    this.data,
    this.bookingId,
    required this.isRead,
    required this.createdAt,
  });

  factory DriverNotification.fromJson(Map<String, dynamic> json) {
    return DriverNotification(
      id: json['id'] ?? '',
      notificationType: json['notification_type'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      data: json['data'] as Map<String, dynamic>?,
      bookingId: json['booking_id'],
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  // Get icon asset based on notification type
  String get iconAsset {
    switch (notificationType) {
      case 'new_ride':
        return 'assets/icons/driver.png';
      case 'ride_cancelled':
        return 'assets/icons/support.png';
      case 'upcoming_ride':
        return 'assets/icons/calendar.png';
      case 'document_expiry':
        return 'assets/icons/calendar.png';
      default:
        return 'assets/icons/calendar.png';
    }
  }

  // Get icon color based on notification type
  int get iconColorValue {
    switch (notificationType) {
      case 'new_ride':
        return 0xFFD4A843;
      case 'ride_cancelled':
        return 0xFFFF383C;
      case 'upcoming_ride':
        return 0xFF11A0B3;
      case 'document_expiry':
        return 0xFFFFA571;
      default:
        return 0xFF11A0B3;
    }
  }

  // Get icon background color based on notification type
  int get iconBgColorValue {
    switch (notificationType) {
      case 'new_ride':
        return 0xFFFDF6E3;
      case 'ride_cancelled':
        return 0xFFFAE4E4;
      case 'upcoming_ride':
        return 0xFFE4F6FA;
      case 'document_expiry':
        return 0xFFFAECE4;
      default:
        return 0xFFE4F6FA;
    }
  }

  // Get icon data (for some types)
  bool get usesCustomIcon => notificationType == 'ride_cancelled';

  // Formatted time ago like "5 min ago"
  String get timeAgo {
    final dateTime = DateTime.tryParse(createdAt);
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'time_just_now'.tr();
    } else if (difference.inMinutes < 60) {
      final m = difference.inMinutes;
      return m == 1
          ? 'time_minute_ago'.tr(namedArgs: {'count': '$m'})
          : 'time_minutes_ago'.tr(namedArgs: {'count': '$m'});
    } else if (difference.inHours < 24) {
      final h = difference.inHours;
      return h == 1
          ? 'time_hour_ago'.tr(namedArgs: {'count': '$h'})
          : 'time_hours_ago'.tr(namedArgs: {'count': '$h'});
    } else if (difference.inDays < 7) {
      final d = difference.inDays;
      return d == 1
          ? 'time_day_ago'.tr(namedArgs: {'count': '$d'})
          : 'time_days_ago'.tr(namedArgs: {'count': '$d'});
    } else if (difference.inDays < 30) {
      final w = (difference.inDays / 7).floor();
      return w == 1
          ? 'time_week_ago'.tr(namedArgs: {'count': '$w'})
          : 'time_weeks_ago'.tr(namedArgs: {'count': '$w'});
    } else if (difference.inDays < 365) {
      final mo = (difference.inDays / 30).floor();
      return mo == 1
          ? 'time_month_ago'.tr(namedArgs: {'count': '$mo'})
          : 'time_months_ago'.tr(namedArgs: {'count': '$mo'});
    } else {
      final y = (difference.inDays / 365).floor();
      return y == 1
          ? 'time_year_ago'.tr(namedArgs: {'count': '$y'})
          : 'time_years_ago'.tr(namedArgs: {'count': '$y'});
    }
  }
}
