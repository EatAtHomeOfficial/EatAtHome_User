import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../../core/controllers/introduction_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../widgets/introductiontile.dart';
import '../widgets/meal_subscription_card.dart';
import '../widgets/trustbadge_row.dart';
import '../widgets/trusted_by_widget.dart';

class IntroductionScreen extends StatelessWidget {
  const IntroductionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    IntroductionController controller = Get.put(
      IntroductionController(),
    );

    return WillPopScope(
      onWillPop: () async {
        final now = DateTime.now();
        final isBackQuick =
            now.difference(controller.lastPressed) < Duration(seconds: 2);
        controller.lastPressed = now;

        if (!isBackQuick) {
          // First back press → show toast
          Get.snackbar(
            "Exit",
            "Press back again to confirm exit",
            // snackPosition: SnackPosition.BOTTOM,
            duration: Duration(seconds: 1),
          );
          return Future.value(false); // Stay on screen
        } else {
          // Second back press → open dialog
          _showExitPopup(context);
          return Future.value(false);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Image.asset(
              "assets/img/introduction/introduction_bg.jpeg",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 00, right: 15, left: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/img/HOME-FOOD-LOGO1.png',
                          height: 80,
                          width: 80,
                        ),
                      ),
                      Text(
                        "Good food.",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Made at home.",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xff5E7F18),
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Delivered with love",
                            style: GoogleFonts.dancingScript(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xffB36B3A),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Image.asset(
                            "assets/img/homescreen/home_decor_heart.png",
                            width: 30,
                            height: 30,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TrustedByWidget(
                        profileImages: const [
                          "assets/img/introduction/circleavatar_01.png",
                          "assets/img/introduction/circleavatar_02.png",
                          "assets/img/introduction/circleavatar_01.png",
                        ],
                        familyCount: "300+ families",
                        rating: 4.8,
                      ),
                      const SizedBox(height: 10),
                      const MealSubscriptionCard(),
                      const SizedBox(height: 10),
                      const ActionOptionsRow(),
                      const SizedBox(height: 10),
                      // OfferBannerCard(
                      //   imagePath: "assets/img/introduction/gift_box.png",
                      //   title: "Get 20% OFF",
                      //   subtitle: "on your first subscription",
                      //   onTap: () {
                      //     if (storageService.isLoggedIn())
                      //       Get.toNamed(AppRoutes.subscriptionType);
                      //     else
                      //       Get.toNamed(AppRoutes.login);
                      //   },
                      // ),
                      // const SizedBox(height: 20),
                      const TrustBadgesRow(
                        items: [
                          TrustBadgeItem(
                            icon: Icons.eco_outlined,
                            title: "Natural\nIngredients",
                          ),
                          TrustBadgeItem(
                            icon: Icons.verified_user_outlined,
                            title: "Hygienic\nKitchen",
                          ),
                          TrustBadgeItem(
                            icon: Icons.favorite_border,
                            title: "Home-style\nTaste",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitPopup(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text("Exit App"),
        content: Text("Are you sure you want to exit?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text("No"),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Future.delayed(const Duration(milliseconds: 200), () {
                // Exit app
                Get.close(10);
              });
            },
            child: Text("Yes"),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
}
