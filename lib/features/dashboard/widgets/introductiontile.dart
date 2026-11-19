import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/data/services/storage_service.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/notification_helper.dart';

class ActionOptionCard extends StatelessWidget {
  final String title;
  final Color titleColor;
  final String description;
  final String imagePath;
  final Color backgroundColor;
  final Color buttonColor;
  final VoidCallback? onTap;

  const ActionOptionCard({
    key,
    required this.title,
    required this.titleColor,
    required this.description,
    required this.imagePath,
    required this.backgroundColor,
    required this.buttonColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 180,
          color: backgroundColor,
          child: Stack(
            children: [
              // Illustration bleeding off the bottom-right edge
              Positioned(
                right: -10,
                bottom: -6,
                child: Image.asset(
                  imagePath,
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),

              // Text + button content
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 10, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3A3A3A),
                        height: 1.35,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onTap,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: buttonColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionOptionsRow extends StatelessWidget {
  const ActionOptionsRow({key});

  @override
  Widget build(BuildContext context) {
    final StorageService storageService = Get.find<StorageService>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ActionOptionCard(
            title: "Express",
            titleColor: const Color(0xffF76B1C),
            description: "Fresh meals delivered in 60 mins",
            imagePath: "assets/img/introduction/order_now_scooter.png",
            backgroundColor: const Color(0xFFFDEDE0),
            buttonColor: const Color(0xffF76B1C),
            onTap: () {
              storageService.saveHasShownBannerPopup(false);
              Get.toNamed(AppRoutes.dashboard, arguments: {'initialIndex': 0});
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ActionOptionCard(
            title: "Grand Kitchens",
            titleColor: const Color(0xff2E6B1F),
            description: "# Exclusive preparation",
            imagePath: "assets/img/introduction/pre_order_calendar.png",
            backgroundColor: const Color(0xFFE9F0DE),
            buttonColor: const Color(0xff5E8C3A),
            onTap: () {
              storageService.saveHasShownBannerPopup(false);
              // controller.changeTab(1);
              Get.toNamed(AppRoutes.dashboard, arguments: {'initialIndex': 1});
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ActionOptionCard(
            title: "Join as a Home Chef",
            titleColor: const Color(0xffF76B1C),
            description: "Share your cooking skills & earn",
            imagePath: "assets/img/introduction/home_chef.png",
            backgroundColor: const Color(0xFFFDEDE0),
            buttonColor: const Color(0xffF76B1C),
            onTap: () async {
              await _openStore();
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openStore() async {
    String url;
    if (Platform.isAndroid) {
      url =
          'https://play.google.com/store/apps/details?id=com.eatathomehost&pcampaignid=web_share';
    } else if (Platform.isIOS) {
      url = 'https://apps.apple.com/in/app/eat-at-home-host/id6535681828';
    } else {
      // For other platforms, default to Android
      url =
          'https://play.google.com/store/apps/details?id=com.eatathomehost&pcampaignid=web_share';
    }

    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      NotificationHelper.show(
        "Error",
        "Could not open store",
        duration: Duration(seconds: 2),
        isError: true,
      );
    }
  }
}
