
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/settings_service.dart';

class AppColors extends GetxService {


  static Color _parseColor(String? colorString, String fallback) {
    try {
      if (colorString == null || colorString.isEmpty) {
        return Color(int.parse(fallback));
      }
      // Ensure the color string is a valid hex (remove # and add 0xFF prefix)
      final cleanedColor = colorString.replaceFirst('#', '0xFF');
      // Validate hex format (e.g., 0xFFRRGGBB)
      if (RegExp(r'^0xFF[0-9A-Fa-f]{6}$').hasMatch(cleanedColor)) {
        return Color(int.parse(cleanedColor));
      }
      return Color(int.parse(fallback));
    } catch (e) {
      // Log the error if needed (e.g., using logger)
      return Color(int.parse(fallback));
    }
  }

  static Color get primary =>
      _parseColor(Get.find<SettingsService>().settings.value?.mainColor, '0xFFFF5733');
  static Color get secondary =>
      _parseColor(Get.find<SettingsService>().settings.value?.secondColor, '0xFF00C4B4');
  static Color get background =>
      _parseColor(Get.find<SettingsService>().settings.value?.scaffoldColor, '0xFFF5F5F5');
  static Color get textPrimary =>
      _parseColor(Get.find<SettingsService>().settings.value?.accentColor, '0xFF333333');
  static Color get splashBackground => Color(0xFFFFFFFF);
  static Color get loaderColor => Color(0xFFea5c44);
  static Color get blackColor => Color(0xFF000000);
  static Color get greyColor => Color(0xFF808080);

 
  static Color get primaryColorLiteorange => Color(0xffe49630);

  static Color get primaryColororange => Color(0xffc73c1b);



static Color get red =>Color(0xfff01e2c);
static Color get red1 => Color(0xdbef1828);
static Color get green1 => Color(0xff225e28);
static Color get green2 => Color(0xff41af4b);
static Color get green3 => Color(0xff89df88);
static Color get kFBBlue => Color(0xff3b5998);
static Color get textColor => Color(0xff344968);
static Color get orangeColor => Color(0xfffb5600);
static Color get orangeColor2 => Color(0x98fb5600);
static Color get orangeColor1 => Color(0xfff1b398);
static Color get orangeColor3 => Color(0xf2fef0e7);
static Color get pinkColor => Color(0xf2f04d62);
static Color get text_color4 => Color(0xff344968);
static Color get text_color5 => Color(0x1A5D6A7E);

static Color get greyColor1 => Color(0x1bd3d3d3);
static Color get text_color => Color(0xff323232);
static Color get text_color1 => Color(0xff919191);
static Color get text_color3 => Color(0xffc9c9c9);
static Color get text_color2 => Color(0xffDDDDDD);

  // Define other colors as needed
}

  

