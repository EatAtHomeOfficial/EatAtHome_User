import 'dart:math';

import 'package:in_app_update/in_app_update.dart';
import 'package:logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/services/api_service.dart';
import '../data/services/settings_service.dart';
import 'package:get/get.dart';

import '../data/services/storage_service.dart';
import '../routes/app_router.dart';
import '../utils/notification_helper.dart';

class SplashController extends GetxController {
  final SettingsService _settingsService = Get.find<SettingsService>();
  final StorageService storageService = Get.find<StorageService>();
  final Logger logger = Logger();

  final RxString loadingText = ''.obs;

  final List<String> loadingMessages = [
    "Connecting you with nearby home chefs...",
    "Preparing fresh homemade goodness...",
    "Bringing home-cooked meals to your doorstep...",
    "No preservatives. Just home-cooked food.",
    "Finding the best home kitchens near you...",
  ];

  @override
  void onInit() {
    super.onInit();
    _setRandomLoadingMessage();
    _initializeApp();
  }

  void _setRandomLoadingMessage() {
    final random = Random();
    loadingText.value = loadingMessages[random.nextInt(loadingMessages.length)];
  }

  Future<void> _initializeApp() async {
    try {
      await _settingsService.fetchSettings();
      // ADDED: Check for app version and update
      final apiService = Get.find<ApiService>();
      final versionResponse = await apiService.getVersion();
      if (versionResponse != null && versionResponse['success'] == true) {
        final serverVersion = versionResponse['data']['user'].toString();
        logger.i('Server version: $serverVersion');

        // Get app's build number
        final packageInfo = await PackageInfo.fromPlatform();
        final appBuildNumber = packageInfo.buildNumber;
        logger.i('App build number: $appBuildNumber');

        // Compare versions
        if (serverVersion != appBuildNumber) {
          logger.i('Version mismatch detected. Checking for in-app update...');
          try {
            final updateInfo = await InAppUpdate.checkForUpdate();
            if (updateInfo.updateAvailability ==
                UpdateAvailability.updateAvailable) {
              logger.i('Update available. Triggering in-app update.');
              await InAppUpdate.performImmediateUpdate();
              // Note: performImmediateUpdate may not return until the update is installed
            } else {
              logger.i('No update available on Play Store.');
            }
          } catch (e) {
            logger.e('Error checking or performing in-app update: $e');
            // Get.snackbar('Update Error', 'Failed to check for updates: $e');
          }
        } else {
          logger.i('App is up to date.');
        }
      } else {
        logger.e('Failed to fetch version from API');
      }
      await Future.delayed(const Duration(seconds: 2)); // Simulate loading

      //   final apiToken = storageService.getUserToken();
      //   if(apiToken !=null){

      //   }else
      // //  Get.offNamed(AppRoutes.dashboard);
      //   Get.offNamed(AppRoutes.login);
      final hasSeenOnboarding = storageService.getHasSeenOnboarding() ?? false;
      if (hasSeenOnboarding) {
        storageService.saveHasShownBannerPopup(false);
        // controller.changeTab(1);
        Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': 0});

        // Get.offNamed(AppRoutes.introduction);
      } else {
        storageService.setHasSeenOnboarding(true);
        Get.offNamed(AppRoutes.onboarding);
      }

      Logger().i('App initialized successfully');
    } catch (e) {
      NotificationHelper.show('Error', ApiService.getErrorMessage(e));
    }
  }
}
