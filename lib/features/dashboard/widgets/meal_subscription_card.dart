import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/services/storage_service.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/currency_helper.dart';

class MealSubscriptionCard extends StatelessWidget {
  const MealSubscriptionCard({key});

  @override
  Widget build(BuildContext context) {
    final StorageService storageService = Get.find<StorageService>();
    return InkWell(
      onTap: () {
        storageService.saveHasShownBannerPopup(true);
        if (storageService.isLoggedIn())
          Get.toNamed(AppRoutes.subscriptionType);
        else
          Get.toNamed(AppRoutes.login);
      },
      child: SizedBox(
        // width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                image: AssetImage(
                  "assets/img/introduction/introduction_sub_bg.jpeg",
                ),
                fit: BoxFit.contain,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC857),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFB75A00),
                            size: 12,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            "MOST POPULAR",
                            style: GoogleFonts.poppins(
                              fontSize: 08,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFFB75A00),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Meal Subscription",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Home-cooked meals, every day.\nHealthy. Affordable. Hassle-free.",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white,
                        height: 1.35,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 0,
                    runSpacing: 00,
                    children: [
                      SubscriptionItem(
                        icon: "assets/img/introduction/intro_sub_1.png",
                        title: "Fresh &\nHomemade",
                      ),
                      SubscriptionItem(
                        icon: "assets/img/introduction/intro_sub_2.png",
                        title: "Free\nDelivery",
                      ),
                      SubscriptionItem(
                        icon: "assets/img/introduction/intro_sub_3.png",
                        title: "Weekly &\nMonthly",
                      ),
                      SubscriptionItem(
                        icon: "assets/img/introduction/intro_sub_4.png",
                        title: "Pause /\nCancel",
                      ),
                    ],
                  ),
                  const SizedBox(height: 08),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Starting from",
                              style: GoogleFonts.poppins(
                                color: const Color(0xffffd777),
                                fontSize: 12,
                              ),
                            ),
                            RichText(
                              text: TextSpan(
                                children: [
                                  WidgetSpan(
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 5),
                                      child: CurrencyHelper.getCurrencySymbol(
                                        width: 14,
                                        height: 14,
                                        color: const Color(0xffffd777),
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: "99",
                                    style: GoogleFonts.poppins(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xffffd777),
                                    ),
                                  ),
                                  TextSpan(
                                    text: "/day",
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xffffd777),
                                    ),
                                  ),
                                  const WidgetSpan(
                                    child: SizedBox(width: 12),
                                  ),
                                  const WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Icon(
                                      Icons.currency_rupee,
                                      size: 14,
                                      color: Color(0xffffd777),
                                    ),
                                  ),
                                  TextSpan(
                                    text: "109/day",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xffffd777)
                                          .withOpacity(0.8),
                                      decoration: TextDecoration.lineThrough,
                                      decorationThickness: 2,
                                      decorationColor: const Color(0xffffd777),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 100,
                          maxWidth: 120,
                        ),
                        child: SizedBox(
                          height: 34,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xffF76B1C),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              if (storageService.isLoggedIn())
                                Get.toNamed(AppRoutes.subscriptionType);
                              else
                                Get.toNamed(AppRoutes.login);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: const [
                                Flexible(
                                  child: Text(
                                    "Subscribe Now",
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward, size: 12),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SubscriptionItem extends StatelessWidget {
  final String icon;
  final String title;

  const SubscriptionItem({
    key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 55,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.85),
                width: 1.5,
              ),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white12,
              child: Image.asset(
                icon,
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 08,
                  height: 1.25,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
