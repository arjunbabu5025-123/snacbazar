import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import '../firebase_options.dart';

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
      if (kDebugMode) print('user_granted_permission'.tr);
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) print('user_granted_provisional_permission'.tr);
    } else {
      if (kDebugMode) print('user_denied_permission'.tr);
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
            'apns_token_null'.tr);
      }
    } else {
      if (kDebugMode) print('apns_token_available $apnsToken'.tr);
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
      if (kDebugMode) print('new_token $newToken'.tr);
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
          print('notification_tapped ${response.payload}'.tr);
        }
      },
    );
  }

  // Firebase initialization and listeners
  Future<void> firebaseInit() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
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
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  // Show notification manually
  void showMessage(RemoteMessage message) async {
    var androidDetails =  AndroidNotificationDetails(
      'default_channel',
      'default_notifications'.tr,
      channelDescription: 'notification_channel_description'.tr,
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
