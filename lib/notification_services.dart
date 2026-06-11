import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // 🔥 Initialize everything
  static Future<void> initialize() async {
    const AndroidInitializationSettings android =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: android);

    await _plugin.initialize(settings);

    // 🔔 Request permission (Android 13+)
    await FirebaseMessaging.instance.requestPermission();

    // 🔥 Get FCM token (IMPORTANT for testing)
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM TOKEN: $token");

    // 🔥 FOREGROUND MESSAGE
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showNotification(
        title: message.data['title'] ?? '🚨 Emergency Alert',
        body: message.data['body'] ?? 'Ambulance nearby!',
      );
    });

    // 🔥 WHEN USER CLICKS NOTIFICATION
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Notification clicked");
    });
  }

  // 🔥 SHOW LOCAL NOTIFICATION
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'emergency_channel',
      'Emergency Alerts',
      channelDescription: 'Ambulance emergency alerts',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }
}