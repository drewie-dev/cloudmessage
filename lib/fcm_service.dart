import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FCMService {
  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future<void> initialize({
    required void Function(RemoteMessage message, String source) onData,
  }) async {
    final NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Permission status: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Handler used: onMessage');
      debugPrint('Foreground message data: ${jsonEncode(message.data)}');
      onData(message, 'onMessage');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Handler used: onMessageOpenedApp');
      debugPrint('Opened-app message data: ${jsonEncode(message.data)}');
      onData(message, 'onMessageOpenedApp');
    });

    final RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Handler used: getInitialMessage');
      debugPrint('Initial message data: ${jsonEncode(initialMessage.data)}');
      onData(initialMessage, 'getInitialMessage');
    }
  }

  Future<String?> getToken() async {
    final token = await messaging.getToken();
    debugPrint('FCM token: $token');
    return token;
  }
}