// firebase_messaging_service.dart
import 'dart:async';
import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:customerapp/core/storage/prefs_manager.dart';
import 'notification_channel_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('Background notification received ${message.toString()}');
  log('Message ID: ${message.messageId}');
  log('Data: ${message.data}');
}

/// A single event emitted whenever a message arrives in the foreground
/// or is tapped by the user. Screens can listen to this to refresh data.
class FcmEvent {
  final RemoteMessage message;
  final FcmEventType type;

  const FcmEvent(this.message, this.type);

  Map<String, dynamic> get data => message.data;
}

enum FcmEventType { foreground, opened, initial }
//                               ↑         ↑        ↑
//                         onMessage  tap       app opened from killed state

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ─── Global event stream ─────────────────────────────────────────
  final _controller = StreamController<FcmEvent>.broadcast();
  Stream<FcmEvent> get stream => _controller.stream;

  /// Emits the initial message (from a killed state) once the app is ready.
  RemoteMessage? _pendingInitialMessage;

  Future<void> initialize() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    log('Notification permission: ${settings.authorizationStatus}');

    await getFCMToken();

    _messaging.onTokenRefresh.listen(
      (newToken) => log('FCM Token refreshed: $newToken'),
      onError: (error) => log('FCM Token refresh error: $error'),
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      // Store it; emit once the UI has attached a listener
      _pendingInitialMessage = initialMessage;
    }
  }

  /// Called by the root widget after the first frame, so listeners
  /// registered in `initState` receive the initial message too.
  void emitPendingInitialMessage() {
    final msg = _pendingInitialMessage;
    if (msg == null) return;
    _pendingInitialMessage = null;
    _handleNotificationOpened(msg);
  }

  Future<String?> getFCMToken() async {
    try {
      final token = await _messaging.getToken();
      log('FCM TOKEN: ${token ?? 'NULL'}');
      PrefsManager().saveString(PrefsManager.fcmToken, token ?? '');
      return token;
    } catch (e) {
      log('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    log('Foreground notification received ${message.toString()}');
    log('══════════ FOREGROUND FCM MESSAGE ══════════');
    log('messageId:   ${message.messageId}');
    log('sentTime:    ${message.sentTime}');
    log('from:        ${message.from}');
    log('category:    ${message.category}');
    log('collapseKey: ${message.collapseKey}');
    log('ttl:         ${message.ttl}');

    // Notification block (title/body/sound/channel)
    final n = message.notification;
    log('── notification ──');
    log('  title:        ${n?.title}');
    log('  body:         ${n?.body}');
    log('  androidSound: ${n?.android?.sound}');
    log('  androidChan:  ${n?.android?.channelId}');
    log('  androidTag:   ${n?.android?.tag}');
    log('  androidClick: ${n?.android?.clickAction}');
    log('  appleSound:   ${n?.apple?.sound}');
    log('  appleBadge:   ${n?.apple?.badge}');

    // Data block (custom key-value pairs)
    log('── data ──');
    message.data.forEach((k, v) => log('  $k = $v ($v.runtimeType)'));

    log('── raw toString ──');
    log(message.toString());

    log('════════════════════════════════════════════');

    // 1. Show the banner (existing behavior)
    final notification = message.notification;
    if (notification != null) {
      await NotificationChannelService.show(
        id: notification.hashCode,
        title: notification.title ?? '',
        body: notification.body ?? '',
        data: message.data,
        payload: message.data.toString(),
      );
    }

    // 2. Emit event so screens can refresh
    _controller.add(FcmEvent(message, FcmEventType.foreground));
  }

  void _handleNotificationOpened(RemoteMessage message) {
    log('Notification opened');
    log('Message ID: ${message.messageId}');
    log('Data: ${message.data}');

    _controller.add(FcmEvent(message, FcmEventType.opened));
  }

  void dispose() {
    _controller.close();
  }
}
