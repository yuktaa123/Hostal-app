import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/constants/app_constants.dart';

/// Top-level background message handler (must be a top-level function).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is already initialised by this point via the isolate.
  // No UI work here — local notification will auto-display via system tray.
}

/// Manages FCM token registration, foreground notifications, and
/// local notification display.
class NotificationService {
  NotificationService({
    required FirebaseMessaging messaging,
    required FlutterLocalNotificationsPlugin localNotifications,
  })  : _messaging = messaging,
        _localNotifications = localNotifications;

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  // Android notification channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    AppConstants.notifChannelId,
    AppConstants.notifChannelName,
    description: AppConstants.notifChannelDesc,
    importance: Importance.high,
    playSound: true,
  );

  // ─── Initialisation ───────────────────────────────────────

  Future<void> initialise() async {
    // 1. Request permission
    await _requestPermission();

    // 2. Create Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // 3. Initialise flutter_local_notifications
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 4. Handle foreground FCM messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // 5. Background handler is registered in main.dart
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    // Permission granted if settings.authorizationStatus ==
    // AuthorizationStatus.authorized or .provisional
  }

  // ─── Token Management ────────────────────────────────────

  Future<String?> getToken() => _messaging.getToken();

  Stream<String> get tokenStream => _messaging.onTokenRefresh;

  // ─── Foreground Notification Display ─────────────────────

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['route'] as String?,
    );
  }

  // ─── Local Notifications (manual triggers) ────────────────

  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    await _localNotifications.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  Future<void> showScheduledFeeReminder({
    required String studentName,
    required DateTime dueDate,
    required int feeId,
  }) async {
    if (Platform.isAndroid || Platform.isIOS) {
      await _localNotifications.show(
        feeId,
        'Fee Due Reminder',
        'Hi $studentName, your hostel fee is due on ${dueDate.day}/${dueDate.month}/${dueDate.year}. Please pay on time.',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    }
  }

  // ─── Notification Tap Handling ────────────────────────────

  void _onNotificationTapped(NotificationResponse response) {
    // Route based on payload when the user taps a notification.
    // The router will handle navigation from the payload string.
    final route = response.payload;
    if (route != null && route.isNotEmpty) {
      // Emit route — the app router should listen and navigate.
      _navigationPayloadController.add(route);
    }
  }

  // Simple stream so the router can react to notification taps.
  final _navigationPayloadController =
      _StreamController<String>();

  Stream<String> get navigationStream => _navigationPayloadController.stream;

  void dispose() => _navigationPayloadController.close();
}

// ─── Minimal stream controller helper ────────────────────────────────────────

class _StreamController<T> {
  final _listeners = <void Function(T)>[];

  void add(T value) {
    for (final listener in _listeners) {
      listener(value);
    }
  }

  Stream<T> get stream => _Stream<T>(this);

  void close() => _listeners.clear();
}

class _Stream<T> extends Stream<T> {
  _Stream(this._controller);
  final _StreamController<T> _controller;

  @override
  StreamSubscription<T> listen(
    void Function(T event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    if (onData != null) _controller._listeners.add(onData);
    return _NullSubscription<T>();
  }
}

class _NullSubscription<T> implements StreamSubscription<T> {
  @override
  Future<void> cancel() async {}
  @override
  void onData(void Function(T data)? handleData) {}
  @override
  void onError(Function? handleError) {}
  @override
  void onDone(void Function()? handleDone) {}
  @override
  void pause([Future<void>? resumeSignal]) {}
  @override
  void resume() {}
  @override
  bool get isPaused => false;
  @override
  Future<E> asFuture<E>([E? futureValue]) async => futureValue as E;
}
