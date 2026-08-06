import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/widgets/animation_helpers.dart';
import 'subscriptionMeal_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/featured_icons.dart';
import 'widgets/subscription_typeCard.dart';
import 'widgets/whatsapp_banner.dart';

class SubscriptionTypeScreen extends StatelessWidget {
  final controller = Get.isRegistered<SubscriptionController>(
          tag: 'subscription')
      ? Get.find<SubscriptionController>(tag: 'subscription')
      : Get.put(SubscriptionController(), tag: 'subscription', permanent: true);
  // controller.fetchSubscriptionPlans();

  @override
  Widget build(BuildContext context) {
    controller.fetchSubscriptionPlans();
    // controller.fetchBanners();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Main Content
          SvgPicture.asset(
            "assets/img/subscription/subscriptionType_background.svg",
            fit: BoxFit.fill,
            width: double.infinity,
            height: double.infinity,
          ),
          Positioned(
            top: 50,
            right: 20,
            child: InkWell(
              onTap: () {
                Get.toNamed(AppRoutes.subscriptionCart);
              },
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white,
                child: Image.asset(
                  "assets/img/subscription/subscriptionType_cart.png",
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 120),
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Welcome, ${controller.userName.value.capitalizeFirst}!",
                        style: GoogleFonts.nunito(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: Colors.green[900],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "Good food.Good health.Delivered with love.",
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Gap(30),
                  SlideInAnimation(
                    delay: const Duration(milliseconds: 250),
                    beginOffset: const Offset(0.0, 0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ScaleInAnimation(
                            delay: const Duration(milliseconds: 300),
                            beginScale: 0.8,
                            child: SvgPicture.asset(
                                "assets/img/subscription/subscriptionType_calender.svg",
                                width: 40,
                                height: 40)
                            // child: Icon(Icons.calendar_month_rounded,
                            //     size: 40, color: AppColors.orangeColor1),
                            ),
                        // const SizedBox(width: 05),
                        Text(
                          '${'Choose Your Subscription Plan'.tr}',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: LayoutBuilder(builder: (context, constraints) {
                      final double totalWidth = constraints.maxWidth;
                      const double spacing = 16;
                      final double cardWidth = (totalWidth - spacing) / 2;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StandardPlanCard(
                            width: cardWidth,
                            imageUrl:
                                'assets/img/subscription/sub_standard_bg.png',
                            // badgeText: 'Most Popular',
                            title: 'Standard',
                            subtitle: 'Perfect for\nDaily healthy meals!',
                            features: const [
                              'Veg only',
                              'Balanced nutrition',
                              '14 days menu',
                              'Affordable & filling',
                            ],
                            onPressed: () {
                              controller.selectPlanType('Standard');
                              controller.fetchSubscriptionMeals().then((value) {
                                Get.to(() => SubscriptionMealScreen());
                              });
                            },
                          ),
                          const SizedBox(width: spacing),
                          StandardPlanCard(
                            width: cardWidth,
                            imageUrl:
                                'assets/img/subscription/sub_premium_bg.png',
                            title: 'Premium',
                            subtitle: 'Chef curated\nmenus',
                            // availabilityText: '(Available soon)',
                            features: const [
                              'Veg & Non-veg',
                              'Wide verities',
                              '14 days menu',
                              'Millet dishes',
                            ],
                            onPressed: () {
                              controller.selectPlanType('Premium');
                              controller.fetchSubscriptionMeals().then((value) {
                                Get.to(() => SubscriptionMealScreen());
                              });
                            },
                            locked: false,
                          ),
                        ],
                      );
                    }),
                  ),
                  Gap(20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: HoverAnimation(
                      scaleAmount: 0.98,
                      onTap: () {
                        shareToWhatsApp("Hi I need a custom subscription plan",
                            phoneNumber: "7397739811");
                      },
                      child: CustomOrderCard(),
                      // child: Container(
                      //   width: double.infinity,
                      //   padding: const EdgeInsets.all(30),
                      //   decoration: BoxDecoration(
                      //     color: Colors.green[800],
                      //     borderRadius: BorderRadius.circular(16),
                      //     image: DecorationImage(
                      //       image: AssetImage(
                      //           "assets/img/subscription/subscription_whatsapp.png"),
                      //       // image: CachedNetworkImageProvider(
                      //       //     image),
                      //       fit: BoxFit.fill,
                      //     ),
                      //   ),
                      //   child: Row(
                      //     crossAxisAlignment: CrossAxisAlignment.center,
                      //     children: [
                      //       const CircleAvatar(
                      //         radius: 28,
                      //         backgroundColor: Colors.white,
                      //         backgroundImage: NetworkImage(
                      //             'https://images.unsplash.com/photo-1607631568010-a87245c0daf8'),
                      //       ),
                      //       const Gap(12),
                      //       Expanded(
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             Container(
                      //               padding: const EdgeInsets.symmetric(
                      //                   horizontal: 10, vertical: 4),
                      //               decoration: BoxDecoration(
                      //                 color: Colors.green[50],
                      //                 borderRadius: BorderRadius.circular(20),
                      //               ),
                      //               child: Text(
                      //                 'Need something special?',
                      //                 style: GoogleFonts.nunito(
                      //                   fontSize: 11,
                      //                   fontWeight: FontWeight.bold,
                      //                   color: Colors.green[900],
                      //                 ),
                      //               ),
                      //             ),
                      //             // const Gap(6),
                      //             // Text(
                      //             //   'For Custom orders\nplease reach us in',
                      //             //   style: GoogleFonts.poppins(
                      //             //     fontSize: 15,
                      //             //     fontWeight: FontWeight.w600,
                      //             //     color: Colors.white,
                      //             //   ),
                      //             // ),
                      //             // const Gap(4),
                      //             // Text(
                      //             //   '7397 7398 11/22',
                      //             //   style: GoogleFonts.poppins(
                      //             //     fontSize: 18,
                      //             //     fontWeight: FontWeight.w800,
                      //             //     color: Colors.white,
                      //             //   ),
                      //             // ),
                      //           ],
                      //         ),
                      //       ),
                      //       // const Gap(8),
                      //       // Container(
                      //       //   padding: const EdgeInsets.all(10),
                      //       //   decoration: const BoxDecoration(
                      //       //     color: Colors.white,
                      //       //     shape: BoxShape.circle,
                      //       //   ),
                      //       //   child: Icon(
                      //       //     Icons.call,
                      //       //     color: Colors.green[700],
                      //       //   ),
                      //       // ),
                      //     ],
                      //   ),
                      // ),
                    ),
                  ),
                  Gap(20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: FeaturesWidget(),
                  ),
                ],
              ),
            ),
          ),

          // Image.asset(
          //   "assets/img/food_back.png",
          //   fit: BoxFit.cover,
          //   width: double.infinity,
          //   height: double.infinity,
          // ),
          // Padding(
          //   padding: const EdgeInsets.only(top: 100),
          //   child: Column(
          //     mainAxisAlignment: MainAxisAlignment.start,
          //     children: [
          //       Row(
          //         mainAxisAlignment: MainAxisAlignment.end,
          //         children: [
          //           FadeInAnimation(
          //             delay: const Duration(milliseconds: 100),
          //             child: Padding(
          //               padding: const EdgeInsets.only(right: 15),
          //               child: HoverAnimation(
          //                 scaleAmount: 0.98,
          //                 child: CircleAvatar(
          //                   backgroundColor: Colors.grey.withOpacity(0.5),
          //                   child: IconButton(
          //                     icon: Icon(Icons.shopping_cart,
          //                         color: AppColors.primaryColororange),
          //                     onPressed: () {
          //                       Get.toNamed(AppRoutes.subscriptionCart);
          //                     },
          //                   ),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //       const SizedBox(height: 10),
          //       FadeInAnimation(
          //         delay: const Duration(milliseconds: 150),
          //         duration: const Duration(milliseconds: 600),
          //         child: Padding(
          //           padding: const EdgeInsets.only(left: 10),
          //           child: Text(
          //             '${'Welcome,'.tr} ${controller.userName.value.capitalizeFirst}!',
          //             style: GoogleFonts.poppins(
          //                 fontSize: 28, fontWeight: FontWeight.bold),
          //           ),
          //         ),
          //       ),
          //       const SizedBox(height: 20),
          //       SlideInAnimation(
          // delay: const Duration(milliseconds: 250),
          // beginOffset: const Offset(0.0, 0.1),
          //         child: Column(
          //           children: [
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: [
          //     ScaleInAnimation(
          //       delay: const Duration(milliseconds: 300),
          //       beginScale: 0.8,
          //       child: Icon(Icons.calendar_month_rounded,
          //           size: 40, color: AppColors.primaryColororange),
          //     ),
          //     const SizedBox(width: 10),
          //     Text(
          //       '${'Choose Your Subscription Plan'.tr}',
          //       style: GoogleFonts.poppins(
          //           fontSize: 20, fontWeight: FontWeight.w600),
          //     ),
          //   ],
          // ),
          //             Gap(30),
          //             Row(
          //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
          //                 children: [
          //                   StaggeredAnimation(
          //                     index: 0,
          //                     baseDuration: const Duration(milliseconds: 500),
          //                     staggerDelay: const Duration(milliseconds: 100),
          //                     child: _typeCard('Standard', Colors.white, true,
          //                         "Wholesome meals for everyday!", ""),
          //                   ),
          //                   Obx(() => StaggeredAnimation(
          //                         index: 1,
          //                         baseDuration:
          //                             const Duration(milliseconds: 500),
          //                         staggerDelay:
          //                             const Duration(milliseconds: 100),
          //                         child: _typeCard(
          //                             'Premium',
          //                             Colors.purple.shade600,
          //                             controller.isPremiumEnabled.value,
          //                             "Exclusively curated menus",
          //                             "Available soon"),
          //                       )),
          //                 ]),
          //           ],
          //         ),
          //       ),
          //       // const SizedBox(height: 50),
          //     ],
          //   ),
          // ),

          // // Bottom Banner
          // Align(
          //   alignment: Alignment.bottomCenter,
          //   child: Padding(
          //     padding: const EdgeInsets.only(bottom: 200.0),
          //     child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 16),
          //       child: HoverAnimation(
          //         onTap: () {
          //           // // Handle contact us action
          //           // shareToWhatsApp("Hi i need a custom subscription plan",
          //           //     phoneNumber: "9384778907");
          //         },
          //         scaleAmount: 0.98,
          //         child: Obx(
          //           () => controller.isLoadingPlans.value
          //               ? Shimmer.fromColors(
          //                   child: Container(
          //                     width: width,
          //                     height: 200,
          //                   ),
          //                   baseColor: Colors.grey[300]!,
          //                   highlightColor: Colors.grey[100]!,
          //                 )
          //               : ScaleInAnimation(
          //                   delay: const Duration(milliseconds: 500),
          //                   beginScale: 0.95,
          //                   child: Container(
          //                     margin:
          //                         const EdgeInsets.symmetric(horizontal: 0.0),
          //                     height: 150,
          //                     decoration: BoxDecoration(
          //                       borderRadius: BorderRadius.circular(12),
          //                       image: DecorationImage(
          //                         image: CachedNetworkImageProvider(
          //                             controller.banner.value),
          //                         fit: BoxFit.fill,
          //                       ),
          //                     ),
          //                   ),
          //                 ),
          //         ),
          //       ),
          //     ),
          //   ),
          // ),

          // Align(
          //   alignment: Alignment.bottomCenter,
          //   child: Padding(
          //     padding: const EdgeInsets.only(bottom: 70.0),
          //     child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 16),
          //       child: HoverAnimation(
          //         scaleAmount: 0.98,
          //         onTap: () {
          //           // Handle contact us action
          //           shareToWhatsApp("Hi i need a custom subscription plan",
          //               phoneNumber: "7397739811");
          //         },
          //         child: ClipRRect(
          //           borderRadius: BorderRadius.circular(12),
          //           child: Container(
          //             height: 110,
          //             margin: const EdgeInsets.symmetric(horizontal: 0.0),
          //             decoration: BoxDecoration(
          //               borderRadius: BorderRadius.circular(12),
          //               color: AppColors.primaryColororange,
          //               image: DecorationImage(
          //                 image: AssetImage(
          //                     "assets/img/subscription/subscription_whatsapp.png"),
          //                 // image: CachedNetworkImageProvider(
          //                 //     image),
          //                 fit: BoxFit.fill,
          //               ),
          //             ),
          //           ),
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  void shareToWhatsApp(String message, {String? phoneNumber}) async {
    String whatsappUrl;
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      whatsappUrl =
          "whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}";
    } else {
      whatsappUrl = "whatsapp://send?text=${Uri.encodeComponent(message)}";
    }

    final Uri uri = Uri.parse(whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Handle error, e.g., WhatsApp not installed
      print('Could not launch WhatsApp');
    }
  }
}
