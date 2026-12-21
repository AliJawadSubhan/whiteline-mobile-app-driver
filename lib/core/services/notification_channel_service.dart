import 'dart:developer';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationChannelService {
  NotificationChannelService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ─── Channel IDs ─────────────────────────────────────────────
  /// Default channel — uses the system default notification sound.
  static const String defaultChannelId = 'default_channel_v2';
  static const String defaultChannelName = 'General';
  static const String defaultChannelDescription =
      'General notifications and updates.';

  /// Special channel — plays the custom notif.wav sound.
  static const String rideAlertsChannelId = 'high_importance_channel_v3';
  static const String rideAlertsChannelName = 'Ride Alerts';
  static const String rideAlertsChannelDescription =
      'Notifications for ride assignments and updates.';

  /// Key used in the FCM data payload to select the ride-alerts channel.
  /// Set `"channel": "ride_alerts"` (or `"type": "new_trip"`) on the server.
  static const String rideAlertsDataKey = 'channel';
  static const String rideAlertsDataValue = 'ride_alerts';

  static Future<void> init() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    // 1. Default channel (system default sound)
    const AndroidNotificationChannel defaultChannel =
        AndroidNotificationChannel(
          defaultChannelId,
          defaultChannelName,
          description: defaultChannelDescription,
          importance: Importance.high,
          playSound: true,
          // no custom sound → system default
        );
    await androidPlugin?.createNotificationChannel(defaultChannel);

    // 2. Ride Alerts channel (custom notif.wav)
    const AndroidNotificationChannel rideAlertsChannel =
        AndroidNotificationChannel(
          rideAlertsChannelId,
          rideAlertsChannelName,
          description: rideAlertsChannelDescription,
          importance: Importance.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('notification'),
        );
    await androidPlugin?.createNotificationChannel(rideAlertsChannel);

    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initSettings);
  }

  static FlutterLocalNotificationsPlugin get plugin => _plugin;

  /// Whether this payload should use the custom "ride alerts" sound.
  static bool isRideAlert(Map<String, dynamic> data) {
    // 1. Explicit channel marker (preferred — set this on the server)
    final channel = data[rideAlertsDataKey]?.toString();
    if (channel == rideAlertsDataValue) return true;

    // 2. Explicit boolean flag from your server
    final newTrip = data['new_trip'];
    if (newTrip == true || newTrip == 'true') return true;

    // 3. Type-based fallback — include ALL the variants your backend uses
    final type = data['type']?.toString();
    return type == 'new_trip' ||
        type == 'ride_assigned' ||
        type == 'trip_assigned';
  }

  /// Show a notification while the app is in the foreground.
  static Future<void> show({
    required String title,
    required String body,
    Map<String, dynamic>? data,
    String? payload,
    int id = 0,
  }) async {
    final isRideAlert =
        data != null && NotificationChannelService.isRideAlert(data);

    final channelId = isRideAlert ? rideAlertsChannelId : defaultChannelId;
    final channelName = isRideAlert
        ? rideAlertsChannelName
        : defaultChannelName;
    final channelDescription = isRideAlert
        ? rideAlertsChannelDescription
        : defaultChannelDescription;

    log('───────── NotificationChannelService.show() ─────────');
    log('id:      $id');
    log('title:   $title');
    log('body:    $body');
    log('payload: $payload');
    log('channel: $channelId ($channelName)');
    log('sound:   ${isRideAlert ? "notif (raw)" : "system default"}');
    log('icon:    @drawable/ic_notification');

    try {
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            // Only set a custom sound for the ride-alerts channel.
            // If sound is null, Android uses the channel's configured sound,
            // which for the default channel = system default.
            sound: isRideAlert
                ? const RawResourceAndroidNotificationSound('notification')
                : null,
            icon: '@drawable/ic_notification',
          );

      final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        // iOS doesn't use channels — just pick the sound file.
        sound: isRideAlert ? 'notification.wav' : null,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      log('Calling _plugin.show(...)');
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );

      log('_plugin.show() completed.');
      log('──────────────────────────────────────────────────────');
    } catch (e, st) {
      log('❌ Error in NotificationChannelService.show(): $e');
      log('StackTrace: $st');
      log('──────────────────────────────────────────────────────');
    }
  }
}
