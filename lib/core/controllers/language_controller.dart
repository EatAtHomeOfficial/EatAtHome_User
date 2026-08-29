import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/services/storage_service.dart';

class LanguageController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final Rx<Locale> currentLocale = const Locale('en', 'US').obs;

  // Supported languages: Arabic, English, Tamil
  final List<Map<String, dynamic>> supportedLanguages = [
    {
      'code': 'en',
      'countryCode': 'US',
      'name': 'English',
      'nativeName': 'English',
      'flag': '🇺🇸',
    },
    {
      'code': 'ar',
      'countryCode': 'SA',
      'name': 'Arabic',
      'nativeName': 'العربية',
      'flag': '🇸🇦',
    },
    {
      'code': 'ta',
      'countryCode': 'IN',
      'name': 'Tamil',
      'nativeName': 'தமிழ்',
      'flag': '🇮🇳',
    },
  ];

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  void _loadSavedLanguage() {
    final savedLanguageCode = _storageService.getLanguageCode();
    final savedCountryCode = _storageService.getCountryCode();

    if (savedLanguageCode != null && savedCountryCode != null) {
      currentLocale.value = Locale(savedLanguageCode, savedCountryCode);
      if (!Get.testMode) Get.updateLocale(currentLocale.value);
    } else {
      // Default to English
      currentLocale.value = const Locale('en', 'US');
      if (!Get.testMode) Get.updateLocale(currentLocale.value);
    }
  }

  Future<void> changeLanguage(String languageCode, String countryCode) async {
    try {
      currentLocale.value = Locale(languageCode, countryCode);
      await _storageService.saveLanguageCode(languageCode);
      await _storageService.saveCountryCode(countryCode);
      Get.updateLocale(currentLocale.value);
      Get.back(); // Close dialog if open
      Get.snackbar(
        'language_changed'.tr,
        '${'language_changed_to'.tr} ${_getLanguageName(languageCode)}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to change language',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String _getLanguageName(String code) {
    final language = supportedLanguages.firstWhereOrNull(
      (lang) => lang['code'] == code,
    );
    return language?['name'] ?? 'English';
  }

  bool isCurrentLanguage(String languageCode) {
    return currentLocale.value.languageCode == languageCode;
  }
}
