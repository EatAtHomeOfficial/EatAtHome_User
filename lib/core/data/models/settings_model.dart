class SettingsModel {
  final String appName;
  // final bool enableStripe;
  // final String defaultTax;
  final String defaultCurrency;
  // final String fcmKey;
  // final bool enablePaypal;
  final String mainColor;
  final String mainDarkColor;
  final String secondColor;
  final String secondDarkColor;
  final String accentColor;
  final String accentDarkColor;
  final String scaffoldDarkColor;
  final String scaffoldColor;
  final String googleMapsKey;
  final String mobileLanguage;
  final String appVersion;
  final bool enableVersion;
  final String defaultCurrencyDecimalDigits;
  final bool currencyRight;
  // final String homeSection1;
  // final String homeSection2;
  // final String homeSection3;
  // final String homeSection4;
  // final String homeSection5;
  // final String homeSection6;
  // final String homeSection7;
  // final String homeSection8;
  // final String homeSection9;
  // final String homeSection10;
  // final String homeSection11;
  // final String homeSection12;
  // final String homeSection13;
  // final String specialFoodImage;

  SettingsModel({
    required this.appName,
    // required this.enableStripe,
    // required this.defaultTax,
    required this.defaultCurrency,
    // required this.fcmKey,
    // required this.enablePaypal,
    required this.mainColor,
    required this.mainDarkColor,
    required this.secondColor,
    required this.secondDarkColor,
    required this.accentColor,
    required this.accentDarkColor,
    required this.scaffoldDarkColor,
    required this.scaffoldColor,
    required this.googleMapsKey,
    required this.mobileLanguage,
    required this.appVersion,
    required this.enableVersion,
    required this.defaultCurrencyDecimalDigits,
    required this.currencyRight,
    // required this.homeSection1,
    // required this.homeSection2,
    // required this.homeSection3,
    // required this.homeSection4,
    // required this.homeSection5,
    // required this.homeSection6,
    // required this.homeSection7,
    // required this.homeSection8,
    // required this.homeSection9,
    // required this.homeSection10,
    // required this.homeSection11,
    // required this.homeSection12,
    // required this.homeSection13,
    // required this.specialFoodImage,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      appName: json['app_name'] ?? "",
      // enableStripe: json['enable_stripe'] == '1',
      // defaultTax: json['default_tax'],
      defaultCurrency: json['default_currency'] ?? "",
      // fcmKey: json['fcm_key'],
      // enablePaypal: json['enable_paypal'] == '1',
      mainColor: json['main_color'] ?? "",
      mainDarkColor: json['main_dark_color'] ?? "",
      secondColor: json['second_color'] ?? "",
      secondDarkColor: json['second_dark_color'] ?? "",
      accentColor: json['accent_color'] ?? "",
      accentDarkColor: json['accent_dark_color'] ?? "",
      scaffoldDarkColor: json['scaffold_dark_color'] ?? "",
      scaffoldColor: json['scaffold_color'] ?? "",
      googleMapsKey: json['google_maps_key'] ?? "",
      mobileLanguage: json['mobile_language'] ?? "",
      appVersion: json['app_version'] ?? "",
      enableVersion: json['enable_version'] == '1',
      defaultCurrencyDecimalDigits: json['default_currency_decimal_digits'] ?? "",
      currencyRight: json['currency_right'] == '1',
      // homeSection1: json['home_section_1'],
      // homeSection2: json['home_section_2'],
      // homeSection3: json['home_section_3'],
      // homeSection4: json['home_section_4'],
      // homeSection5: json['home_section_5'],
      // homeSection6: json['home_section_6'],
      // homeSection7: json['home_section_7'],
      // homeSection8: json['home_section_8'],
      // homeSection9: json['home_section_9'],
      // homeSection10: json['home_section_10'],
      // homeSection11: json['home_section_11'],
      // homeSection12: json['home_section_12'],
      // homeSection13: json['home_section_13'],
      // specialFoodImage: json['special_food_image'],
    );
  }
}