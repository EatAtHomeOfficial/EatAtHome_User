import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/language_controller.dart';

class CurrencyHelper {
  /// Get currency symbol widget based on current language
  /// Returns riyal (ر.س) for Arabic, rupee symbol image for others
  static Widget getCurrencySymbol({
    double? height,
    double? width,
    Color? color,
  }) {
    final languageController = Get.find<LanguageController>();
    final isArabic =
        languageController.currentLocale.value.languageCode == 'ar';

    if (isArabic) {
      // Return riyal text for Arabic
      return Text(
        'ر.س',
        style: TextStyle(
          fontSize: height ?? 12,
          fontWeight: FontWeight.w600,
          color: color ?? Colors.black,
        ),
      );
    } else {
      // Return rupee symbol image for other languages
      return Image.asset(
        "assets/img/subscription/rupee_symbol.png",
        color: color,
        height: height ?? 12,
        width: width ?? 12,
      );
    }
  }

  /// Check if current language is Arabic
  static bool isArabic() {
    final languageController = Get.find<LanguageController>();
    return languageController.currentLocale.value.languageCode == 'ar';
  }
}

class CurrencyAmount extends StatelessWidget {
  final String amount;
  final TextStyle? style;
  final double iconSize;
  final Color? iconColor;

  const CurrencyAmount({
    Key? key,
    required this.amount,
    this.style,
    this.iconSize = 14,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.currency_rupee,
          size: iconSize,
          color: iconColor ?? style?.color,
        ),
        Text(amount, style: style),
      ],
    );
  }
}
