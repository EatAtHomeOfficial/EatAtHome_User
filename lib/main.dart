import 'dart:async';
import 'dart:io';

import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/bindings/initial_bindings.dart';
import 'core/config/app_config.dart';
import 'core/controllers/language_controller.dart';
import 'core/routes/app_router.dart';
import 'core/services/facebook_app_events_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/utils/translations/app_translations.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';
import 'package:app_links/app_links.dart';

void handleFreshchatNotification(Map<String, dynamic> message) async {
  if (await Freshchat.isFreshchatNotification(message)) {
    print("Is Freshchat notification");
    Freshchat.handlePushNotification(message);
  }
}

Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  if (Platform.isAndroid) {
    await Firebase.initializeApp();
  }
  handleFreshchatNotification(message.data);
}

final FirebaseAnalytics _firebaseAnalytics = FirebaseAnalytics.instance;
final FirebaseAnalyticsObserver _firebaseObserver =
    FirebaseAnalyticsObserver(analytics: _firebaseAnalytics);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // configure webview platform before using it
  if (Platform.isAndroid) {
    AndroidWebViewPlatform.registerWith();
  }
  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await GetStorage.init();
  await Firebase.initializeApp();
  await _firebaseAnalytics.logAppOpen();
  // Get and store device token
  // final storage = GetStorage();
  // final firebaseMessaging = FirebaseMessaging.instance;
  // final deviceToken = await firebaseMessaging.getToken();
  // if (deviceToken != null) {
  //   await storage.write('device_token', deviceToken);
  //   print('Device Token: $deviceToken');
  //   Freshchat.setPushRegistrationToken(deviceToken);
  // }
  // // Listen for token refresh
  // FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
  //   await storage.write('device_token', newToken);
  //   print('Device Token Refreshed: $newToken');
  //   Freshchat.setPushRegistrationToken(newToken);
  // });
  // // Handle foreground notifications
  // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //   handleFreshchatNotification(message.data);
  //   print('Foreground Notification: ${message.data}');
  // });

  // // Handle background notifications
  // FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

  // Initialize Freshchat
  Freshchat.init(
    APIConfig.freshchatAppId,
    APIConfig.freshchatAppKey,
    APIConfig.freshchatDomain,
    responseExpectationEnabled: true,
    teamMemberInfoVisible: true,
    cameraCaptureEnabled: true,
    gallerySelectionEnabled: true,
    userEventsTrackingEnabled: true,
    errorLogsEnabled: true,
    showNotificationBanneriOS: true,
    fileSelectionEnabled: true,
  );

  APIConfig.environmentBuild = Environments.PRO;

  // Initialize Facebook App Events
  final facebookAppEvents = FacebookAppEventsService();
  await facebookAppEvents.initialize();

  // Log app install (only on first install)
  await facebookAppEvents.logAppInstall();

  // Log app open
  await facebookAppEvents.logAppOpen();
  await PushNotificationService.instance.initialize();

  // Initialize bindings before runApp so LanguageController etc. are available when MyApp builds
  InitialBinding().dependencies();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    initDeepLinks();
    _logAppOpenOnResume();
  }

  void _logAppOpenOnResume() {
    // Log app open when app comes to foreground
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FacebookAppEventsService().logAppOpen();
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();

    super.dispose();
  }

  Future<void> initDeepLinks() async {
    // Handle links
    _linkSubscription = AppLinks().uriLinkStream.listen((uri) {
      debugPrint('onAppLink: $uri');
      // openAppLink(uri);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get language controller (initialized in main before runApp)
    final languageController = Get.find<LanguageController>();

    return Obx(() => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'app_name'.tr,
          // Translations
          translations: AppTranslations(),
          locale: languageController.currentLocale.value,
          fallbackLocale: const Locale('en', 'US'),
          theme: ThemeData(
            primarySwatch: Colors.orange,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          navigatorObservers: <NavigatorObserver>[_firebaseObserver],
          // Localization support
          supportedLocales: languageController.supportedLanguages
              .map(
                (lang) => Locale(lang['code'], lang['countryCode']),
              )
              .toList(),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // getPages: AppPages.routes,
          defaultTransition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 300),
          initialBinding: InitialBinding(),
          initialRoute: AppRoutes.splash,
          getPages: AppRoutes
              .routes, // Assuming you have a Splash screen to show initially
        ));
  }
}
