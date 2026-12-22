import 'dart:convert';

import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';

class NotificationHelpers {
  factory NotificationHelpers() => _instance;
  NotificationHelpers._();
  static final NotificationHelpers _instance = NotificationHelpers._();

  static int generateId(RemoteMessage message) {
    if (message.messageId != null) {
      return message.messageId.hashCode.abs();
    }
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }

  static String? encodePayload(Map<String, dynamic> data) {
    if (data.isEmpty) return null;
    try {
      return jsonEncode(data);
    } on Exception catch (e) {
      Logger().e(e);
      return null;
    }
  }

  static NotificationDetails buildDetails() {
    const android = AndroidNotificationDetails(
      AppConstants.channelId,
      AppConstants.channelName,
      channelDescription: AppConstants.channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      icon: AppConstants.androidIcon,
    );
    const iOS = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return const NotificationDetails(android: android, iOS: iOS);
  }

  static String getTitle(RemoteMessage message) {
    final title =
        message.notification?.title ?? message.data['title'] as String?;
    return title?.trim().isNotEmpty ?? false
        ? title!.trim()
        : AppConstants.defaultTitle;
  }

  static String getBody(RemoteMessage message) {
    final body = message.notification?.body ?? message.data['body'] as String?;
    return body?.trim().isNotEmpty ?? false
        ? body!.trim()
        : AppConstants.defaultBody;
  }

  static Future<void> showNotification(
    RemoteMessage message,
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    await plugin.show(
      id: generateId(message),
      title: getTitle(message),
      body: getBody(message),
      notificationDetails: buildDetails(),
      payload: encodePayload(message.data),
    );
  }

  static AndroidNotificationChannel createChannel() {
    return const AndroidNotificationChannel(
      AppConstants.channelId,
      AppConstants.channelName,
      description: AppConstants.channelDescription,
      importance: Importance.max,
    );
  }
}
