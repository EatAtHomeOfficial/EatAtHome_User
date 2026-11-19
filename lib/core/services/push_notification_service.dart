import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart' hide Importance, Priority;
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../data/services/storage_service.dart';

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StorageService? _storageService;

  final FlutterLocalNotificationsPlugin _localNotification =
      FlutterLocalNotificationsPlugin();

  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  static Future<void> backgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp();

    if (await Freshchat.isFreshchatNotification(message.data)) {
      Freshchat.handlePushNotification(message.data);
    }
  }

  Future<void> initialize() async {
    if (!Get.isRegistered<StorageService>()) {
      Get.put(StorageService(), permanent: true);
    }
    _storageService = Get.find<StorageService>();

    await _requestPermission();

    await _initializeLocalNotification();

    await _getToken();

    _listenTokenRefresh();

    _listenForeground();

    _listenNotificationClick();

    _handleKilledState();

    FirebaseMessaging.onBackgroundMessage(backgroundHandler);
  }

  Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  Future<void> _initializeLocalNotification() async {
    final AndroidInitializationSettings android =
        const AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings settings = InitializationSettings(
      android: android,
      iOS: Platform.isIOS
          ? const DarwinInitializationSettings(
              requestAlertPermission: true,
              requestBadgePermission: true,
              requestSoundPermission: true,
            )
          : null,
    );

    await _localNotification.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint("Notification payload: ${response.payload}");
      },
    );

    if (Platform.isAndroid) {
      final AndroidNotificationChannel channel = AndroidNotificationChannel(
        'eatathome_channel',
        'Home Food India Notifications',
        importance: Importance.high,
      );

      await _localNotification
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  Future<void> _getToken() async {
    final existingToken = _storageService?.getDeviceToken();
    if (existingToken != null && existingToken.isNotEmpty) {
      Freshchat.setPushRegistrationToken(existingToken);
      debugPrint("FCM Token : $existingToken");
      return;
    }

    final token = await _messaging.getToken();

    if (token != null && token.isNotEmpty) {
      _storageService?.saveDeviceToken(token);
      Freshchat.setPushRegistrationToken(token);
      debugPrint("FCM Token : $token");
    }
  }

  void _listenTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _storageService?.saveDeviceToken(token);
      Freshchat.setPushRegistrationToken(token);
      debugPrint("New Token : $token");
    });
  }

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (await Freshchat.isFreshchatNotification(message.data)) {
        Freshchat.handlePushNotification(message.data);
      }

      _showLocalNotification(message);
    });
  }

  void _listenNotificationClick() {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);
  }

  Future<void> _handleKilledState() async {
    RemoteMessage? message = await _messaging.getInitialMessage();

    if (message != null) {
      _handleNavigation(message);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    await _localNotification.show(
      0,
      message.notification?.title ?? "",
      message.notification?.body ?? "",
      NotificationDetails(
        android: AndroidNotificationDetails(
          "eatathome_channel",
          "Home Food India Notifications",
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: message.data.toString(),
    );
  }

  void _handleNavigation(RemoteMessage message) {
    final data = message.data;
    Logger().d(data);

    // switch (data["type"]) {
    //   case "new_order":
    //     Get.toNamed(
    //       AppRoutes.orderDetails,
    //       arguments: data["order_id"],
    //     );
    //     break;

    //   case "offer":
    //     Get.toNamed(AppRoutes.offerScreen);
    //     break;

    //   case "chat":
    //     Freshchat.showConversations();
    //     break;

    //   default:
    //     Get.toNamed(AppRoutes.dashboard);
    // }
  }
}
