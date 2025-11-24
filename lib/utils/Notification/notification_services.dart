import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:meerolink/main.dart';
import 'package:meerolink/utils/constants.dart';

import '../routes.dart';

// 🔹 Background message handler (MUST be a top-level function, not inside a class)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  logger.d("🔹 Handling a background message: ${message.data}");
}

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    // ✅ Register the background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // ✅ Initialize Local Notifications
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings(
            '@drawable/notification_icon'); // Make sure this icon exists

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings();

    InitializationSettings initializationSettings =
        const InitializationSettings(
            android: androidInitializationSettings,
            iOS: iosInitializationSettings);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // ✅ Handle foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      logger.d("🔹 Handling a Foreground message: ${message.data}");

      // handleNotificationNavigation(message);
      _showNotification(message);
    });

    // ✅ Handle background notification clicks
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      logger.i("🔹 Notification Clicked! Redirecting...");
      handleNotificationNavigation(message);
    });

    initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  }

  Future<void> _showNotification(RemoteMessage message) async {
    if (message.notification == null) {
      logger.i("🚨 No notification payload found! Skipping...");
      return; // Stop execution if there's no notification data
    }
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'default_channel_id', // Channel ID
      'Default Channel', // Channel Name
      channelDescription: 'Used for important notifications', // (optional)
      icon:
          '@drawable/notification_icon', // ✅ Ensure this file exists in res/drawable
      importance: Importance.max,
      priority: Priority.high,
    );
    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      badgeNumber: 0,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0,
      message.notification?.title ?? "No Title",
      message.notification?.body ?? "No Body",
      platformChannelSpecifics,
    );
  }

  void handleNotificationNavigation(RemoteMessage message) {
    logger.d("🔹 Handling Notification Click: ${message.data}");

    if (message.data.containsKey('relatedPage')) {
      String page = message.data['relatedPage'] ?? '';
      String relatedId = message.data['relatedId'] ?? '';

      if (page == 'notificationDetails') {
        Get.toNamed(Routes.notificationDetailPage, arguments: {
          'notificationId': relatedId,
        });
      } else if (page == 'advisoryDetails') {
        Get.toNamed(Routes.advisoryDetails, arguments: {
          'advisoryId': relatedId,
        });
      } else if (page == 'advisoryResponseDetails') {
        Get.toNamed(Routes.advisoryResponseDetails, arguments: {
          'advisoryId': relatedId,
        });
      } else if (page == 'notificationlist') {
        Get.offNamed(Routes.listOfNotification);
      } else {}
    }
    initialMessage = null;
  }

  bool _notificationHandled = false;
  void ifClickNotification() {
    if (initialMessage != null && !_notificationHandled) {
      logger.d(initialMessage!.data);
      handleNotificationNavigation(initialMessage!);
      _notificationHandled = true;
    }
    initialMessage = null;
    FirebaseMessaging.instance.getInitialMessage();
  }
}
