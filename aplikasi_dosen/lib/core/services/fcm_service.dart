import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import 'api_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
}

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<RemoteMessage> _foregroundController =
      StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get onForegroundMessage => _foregroundController.stream;
  String? _currentToken;
  String? get currentToken => _currentToken;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'edunova_channel',
    'Edunova Notifications',
    description: 'Notifikasi akademik, tugas, nilai, dan pembayaran Edunova',
    importance: Importance.high,
  );

  Future<void> init() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _localNotifications.initialize(
        settings: const InitializationSettings(android: androidInit),
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);

      _currentToken = await messaging.getToken();
      if (_currentToken != null) {
        await ApiService.instance.sendFcmToken(_currentToken!);
      }

      messaging.onTokenRefresh.listen((newToken) {
        _currentToken = newToken;
        ApiService.instance.sendFcmToken(newToken);
      });

      FirebaseMessaging.onMessage.listen((message) {
        _foregroundController.add(message);
        final notif = message.notification;
        if (notif != null) {
          _localNotifications.show(
            id: notif.hashCode,
            title: notif.title ?? 'Edunova Academy',
            body: notif.body ?? '',
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                _channel.id,
                _channel.name,
                channelDescription: _channel.description,
                importance: Importance.high,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
              ),
            ),
          );
        }
      });
    } catch (e) {
      debugPrint('FCM init warning: $e');
    }
  }
}
