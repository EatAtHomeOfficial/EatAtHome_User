import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/controllers/introduction_controller.dart';
import '../../../core/controllers/language_controller.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/language_selection_dialog.dart';
import '../widgets/introductiontile.dart';
import '../widgets/meal_subscription_card.dart';
import '../widgets/offer_banner_card.dart';
import '../widgets/trustbadge_row.dart';
import '../widgets/trusted_by_widget.dart';

class IntroductionScreen extends StatelessWidget {
  const IntroductionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Get.find();
    final StorageService storageService = Get.find<StorageService>();
    IntroductionController controller = Get.put(
      IntroductionController(),
    );
    double width = MediaQuery.of(context).size.width;

    final List<Map<String, dynamic>> cards = [
      {
        'image': 'assets/img/order_now.png',
        'heading': 'order_now'.tr,
        'description': 'Home made foods delivered in 60 minutes.'.tr,
        'backgroundImage': 'assets/img/introduction/orderNow_background.png',
      },
      {
        'image': 'assets/img/order_later.png',
        'heading': 'pre_order'.tr,
        'description': 'Schedule your orders for a hassle-free experience.'.tr,
        'backgroundImage': 'assets/img/introduction/preorder_background.png',
      },
      {
        'image': 'assets/img/subscription_icon.png',
        'heading': 'subscription'.tr,
        'description': 'Flexible weekly and monthly plans.'.tr,
        'backgroundImage':
            'assets/img/introduction/subscription_background.png',
      },
      {
        'image': 'assets/img/home_chef_icon.png',
        'heading': 'become a homechef'.tr,
        'description': 'Share your culinary expertise.'.tr,
        'backgroundImage': 'assets/img/introduction/homechef_background.png',
      },
    ];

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

            // SingleChildScrollView(
            //   child: Padding(
            //     padding: EdgeInsets.only(
            //         top: MediaQuery.of(context).padding.top + 60.0,
            //         bottom: 20.0,
            //         left: 12.0,
            //         right: 12.0),
            //     child: Column(
            //       children: [
            // Image.asset(
            //   'assets/img/HOME-FOOD-LOGO1.png',
            //   height: 120,
            //   width: 120,
            // ),

            //         const Gap(20),
            //         // Staggered Grid
            //         Padding(
            //           padding: const EdgeInsets.symmetric(horizontal: 16.0),
            //           child: StaggeredGrid.count(
            //             crossAxisCount: 4,
            //             mainAxisSpacing: 1,
            //             crossAxisSpacing: 4,
            //             children: [
            //               StaggeredGridTile.count(
            //                 crossAxisCellCount: 2,
            //                 mainAxisCellCount: 3,
            //                 child: InkWell(
            //                     onTap: () {
            //                       // controller.changeTab(0);
            // storageService.saveHasShownBannerPopup(false);
            // Get.toNamed(AppRoutes.dashboard,
            //     arguments: {'initialIndex': 0});
            //                     },
            //                     child: _buildCard(cards[0])),
            //               ),
            //               StaggeredGridTile.count(
            //                 crossAxisCellCount: 2,
            //                 mainAxisCellCount: 3,
            //                 child: InkWell(
            //                     onTap: () {
            // storageService.saveHasShownBannerPopup(false);
            // // controller.changeTab(1);
            // Get.toNamed(AppRoutes.dashboard,
            //     arguments: {'initialIndex': 1});
            //                     },
            //                     child: _buildCard(cards[1])),
            //               ),
            //               StaggeredGridTile.count(
            //                 crossAxisCellCount: 4,
            //                 mainAxisCellCount: 2,
            //                 child: InkWell(
            //                     onTap: () {
            //                       // Get.snackbar("Subscription", "In your area Subscription fetaure is coming soon!");
            // if (storageService.isLoggedIn())
            //   Get.toNamed(AppRoutes.subscriptionType);
            // else
            //   Get.toNamed(AppRoutes.login);
            //                     },
            //                     child: _buildHorizontalCard(cards[2])),
            //               ),
            //               StaggeredGridTile.count(
            //                 crossAxisCellCount: 4,
            //                 mainAxisCellCount: 2,
            //                 child: InkWell(
            //                     onTap: () {
            //                       _openStore();
            //                     },
            //                     child: _buildHorizontalCard(cards[3])),
            //               ),
            //             ],
            //           ),
            //         ),
            //         const Gap(20),
            //       ],
            //     ),
            //   ),
            // ),
            // // Language selection button in top right corner - placed after scroll view to ensure it's on top
            // SafeArea(
            //   child: Align(
            //     alignment: Alignment.topRight,
            //     child: Padding(
            //       padding: const EdgeInsets.all(16.0),
            //       child: Builder(
            //         builder: (context) {
            //           try {
            //             if (!Get.isRegistered<LanguageController>()) {
            //               return const SizedBox.shrink();
            //             }
            //             final languageController =
            //                 Get.find<LanguageController>();
            //             return Obx(() {
            //               final currentLang = languageController
            //                   .supportedLanguages
            //                   .firstWhereOrNull(
            //                 (lang) =>
            //                     lang['code'] ==
            //                     languageController
            //                         .currentLocale.value.languageCode,
            //               );
            //               return Material(
            //                 color: Colors.transparent,
            //                 child: InkWell(
            //                   onTap: () {
            //                     try {
            //                       Get.dialog(const LanguageSelectionDialog());
            //                     } catch (e) {
            //                       Get.snackbar(
            //                         'Error',
            //                         'Unable to open language selection',
            //                         snackPosition: SnackPosition.BOTTOM,
            //                       );
            //                     }
            //                   },
            //                   borderRadius: BorderRadius.circular(20),
            //                   child: Container(
            //                     padding: const EdgeInsets.symmetric(
            //                         horizontal: 12, vertical: 8),
            //                     decoration: BoxDecoration(
            //                       color: Colors.white.withOpacity(0.9),
            //                       borderRadius: BorderRadius.circular(20),
            //                       boxShadow: [
            //                         BoxShadow(
            //                           color: Colors.black.withOpacity(0.1),
            //                           blurRadius: 4,
            //                           offset: const Offset(0, 2),
            //                         ),
            //                       ],
            //                     ),
            //                     child: Row(
            //                       mainAxisSize: MainAxisSize.min,
            //                       children: [
            //                         Icon(
            //                           Icons.language,
            //                           size: 20,
            //                           color: AppColors.primaryColororange,
            //                         ),
            //                         const Gap(6),
            //                         Text(
            //                           currentLang?['name'] ?? 'English',
            //                           style: GoogleFonts.poppins(
            //                             fontSize: 14,
            //                             fontWeight: FontWeight.w600,
            //                             color: AppColors.primaryColororange,
            //                           ),
            //                         ),
            //                       ],
            //                     ),
            //                   ),
            //                 ),
            //               );
            //             });
            //           } catch (e) {
            //             return const SizedBox.shrink();
            //           }
            //         },
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // Widget _buildHorizontalCard(Map<String, dynamic> card) {
  //   return Card(
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     color: Colors.white,
  //     surfaceTintColor: Colors.white,
  //     elevation: 4,
  //     child: Container(
  //       color: AppColors.orangeColor1.withOpacity(0.1),
  //       child: Padding(
  //         padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Column(
  //               mainAxisAlignment: MainAxisAlignment.start,
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Image.asset(
  //                   card['image'],
  //                   height: 50,
  //                   width: 50,
  //                   fit: BoxFit.contain,
  //                   errorBuilder: (context, error, stackTrace) =>
  //                       const Icon(Icons.error, size: 80),
  //                 ),
  //                 const Gap(10),
  //                 Text(
  //                   card['heading'],
  //                   style: GoogleFonts.poppins(
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.bold,
  //                     color: AppColors.primary,
  //                   ),
  //                   textAlign: TextAlign.center,
  //                 ),
  //                 const Gap(8),
  //                 SizedBox(
  //                   width: 250,
  //                   child: Text(
  //                     card['description'],
  //                     style: GoogleFonts.poppins(
  //                       fontSize: 12,
  //                       color: AppColors.text_color,
  //                     ),
  //                     textAlign: TextAlign.start,
  //                     maxLines: 3,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ),
  //                 // if(card["heading"] == "Order Now" || card["heading"] == "Pre Order") ...[
  //                 // Align(
  //                 //   alignment: Alignment.bottomRight,
  //                 //   child: Image.asset(
  //                 //     card['backgroundImage'],
  //                 //     fit: BoxFit.cover,
  //                 //     width: 60,
  //                 //     height: 60,
  //                 //   ),
  //                 // ),
  //                 // ],
  //               ],
  //             ),
  //             Column(
  //               mainAxisAlignment: MainAxisAlignment.end,
  //               crossAxisAlignment: CrossAxisAlignment.end,
  //               children: [
  //                 Image.asset(
  //                   card['backgroundImage'],
  //                   fit: BoxFit.cover,
  //                   width: 40,
  //                   height: 40,
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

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

  Widget _buildCard(Map<String, dynamic> card) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 8,
      child: Container(
        // decoration: BoxDecoration(
        //   image: DecorationImage(
        //     image: AssetImage(card['backgroundImage']),
        //     fit: BoxFit.cover,
        //     alignment: Alignment.bottomRight,
        //     opacity: 0.2,
        //   ),

        // ),
        color: AppColors.orangeColor1.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Image.asset(
                  card['image'],
                  height: 50,
                  width: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.error, size: 80),
                ),
              ),
              const Gap(10),
              Align(
                alignment: Alignment.topCenter,
                child: Card(
                  elevation: 5,
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color:
                            AppColors.primaryColorLiteorange.withOpacity(0.1)),
                    padding: EdgeInsets.all(4),
                    child: Text(
                      card['heading'],
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              const Gap(8),
              Text(
                card['description'],
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.text_color,
                ),
                textAlign: TextAlign.start,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (card["heading"] == "Order Now" ||
                  card["heading"] == "Pre Order") ...[
                Align(
                  alignment: Alignment.bottomRight,
                  child: Image.asset(
                    card['backgroundImage'],
                    fit: BoxFit.cover,
                    width: 60,
                    height: 60,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
