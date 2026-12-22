// ignore_for_file: document_ignores

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:diva_driver/core/notifications/notification_helpers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';

class NotificationService {
  factory NotificationService() => _instance;
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin? _plugin;
  bool _initialized = false;
  final _tapController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onTap => _tapController.stream;
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _plugin = FlutterLocalNotificationsPlugin();
      await _plugin!.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _onTap,
      );
      if (Platform.isAndroid) {
        await _createChannel();
      }
      await _setupListeners();
      _initialized = true;
    } catch (e) {
      Logger().e('Init error: $e');
      rethrow;
    }
  }

  Future<void> _createChannel() async {
    final channel = NotificationHelpers.createChannel();
    await _plugin!
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> _setupListeners() async {
    // This shows the notification when the app on foreground ON IOS
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _handleMessage(initial);
    FirebaseMessaging.onMessage.listen(_showForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  Future<void> requestPermission() async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      final token = await getToken();
      Logger().i('FCM Token: $token');
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    // iOS presents messages with a notification payload itself (see
    // setForegroundNotificationPresentationOptions); showing a local one too
    // would duplicate it.
    if (Platform.isIOS && message.notification != null) return;
    if (_plugin != null) {
      await NotificationHelpers.showNotification(message, _plugin!);
    }
  }

  void _handleMessage(RemoteMessage message) {
    if (message.data.isNotEmpty) {
      _tapController.add(message.data);
    }
  }

  void _onTap(NotificationResponse response) {
    if (response.payload != null && response.payload!.isNotEmpty) {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      _tapController.add(data);
    }
  }

  static Future<String?> getToken() async {
    if (Platform.isIOS && !await _isApnsTokenReady()) {
      return null;
    }
    // ignore: deprecated_member_use
    return await _messaging.getToken();
  }

  static Future<void> subscribeToTopic(String topic) async {
    if (Platform.isIOS) {
      if (await _isApnsTokenReady()) {
        await _messaging.subscribeToTopic(topic);
      }
      return;
    }
    await _messaging.subscribeToTopic(topic);
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    if (Platform.isIOS) {
      if (await _isApnsTokenReady()) {
        await _messaging.unsubscribeFromTopic(topic);
      }
      return;
    }
    await _messaging.unsubscribeFromTopic(topic);
  }

  /// iOS must have an APNS token before `getToken()` / `subscribeToTopic()`.
  /// Newer firebase_messaging throws `apns-token-not-set` instead of returning
  /// null
  static Future<bool> _isApnsTokenReady() async {
    var apnsToken = await _readApnsToken();
    if (apnsToken != null) return true;

    await Future<void>.delayed(const Duration(seconds: 3));
    apnsToken = await _readApnsToken();
    return apnsToken != null;
  }

  static Future<String?> _readApnsToken() async {
    try {
      return await _messaging.getAPNSToken();
    } on FirebaseException catch (e) {
      if (e.code == 'apns-token-not-set') return null;
      rethrow;
    }
  }

  Future<void> dispose() async {
    await _tapController.close();
  }
}
