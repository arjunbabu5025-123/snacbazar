import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';

class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Request notification permission from the user (iOS)
  Future<void> requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) print('User granted provisional permission');
    } else {
      if (kDebugMode) print('User denied permission');
    }
  }

  // Fetch the APNS token safely (for iOS only)
  Future<String?> _getAPNSTokenSafely() async {
    if (!Platform.isIOS) return null;

    String? apnsToken;
    int retries = 0;

    // Retry a few times to ensure APNS token gets assigned
    while (apnsToken == null && retries < 5) {
      apnsToken = await messaging.getAPNSToken();
      if (apnsToken == null) {
        await Future.delayed(const Duration(seconds: 2));
        retries++;
      }
    }

    if (apnsToken == null) {
      if (kDebugMode) {
        print(
            'APNS token still null after retries, iOS may not have registered yet');
      }
    } else {
      if (kDebugMode) print('APNS token available: $apnsToken');
    }

    return apnsToken;
  }

  // Safe getToken call
  Future<String?> getDeviceToken() async {
    if (Platform.isIOS) {
      await _getAPNSTokenSafely(); // ensures token is ready
    }
    return await messaging.getToken();
  }

  // Listen for token refresh
  Future<void> isTokenRefresh() async {
    messaging.onTokenRefresh.listen((String newToken) {
      if (kDebugMode) print('New token: $newToken');
      // Update your server with the new token if necessary
    });
  }

  // Initialize local notifications
  Future<void> initLocalNotification() async {
    var androidInitSettings =
        const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInitSettings = const DarwinInitializationSettings();
    var initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (kDebugMode) {
          print('Notification tapped: ${response.payload}');
        }
      },
    );
  }

  // Firebase initialization and listeners
  Future<void> firebaseInit() async {
    await Firebase.initializeApp();
    await initLocalNotification();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showMessage(message);
      }
    });
  }

  // Background handler
  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp();
  }

  // Show notification manually
  void showMessage(RemoteMessage message) async {
    var androidDetails = const AndroidNotificationDetails(
      'default_channel',
      'Default Notifications',
      channelDescription: 'Used for important notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    var iosDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    var notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      message.notification?.title,
      message.notification?.body,
      notificationDetails,
    );
  }
}
