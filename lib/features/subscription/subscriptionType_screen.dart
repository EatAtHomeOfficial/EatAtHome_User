import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/widgets/animation_helpers.dart';
import 'subscriptionMeal_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionTypeScreen extends StatelessWidget {
  final controller = Get.put(SubscriptionController());
  // controller.fetchSubscriptionPlans();

  @override
  Widget build(BuildContext context) {
    controller.fetchSubscriptionPlans();
    controller.fetchBanners();
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Main Content
          Image.asset(
            "assets/img/food_back.png",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 100),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FadeInAnimation(
                      delay: const Duration(milliseconds: 100),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 15),
                        child: HoverAnimation(
                          scaleAmount: 0.98,
                          child: CircleAvatar(
                            backgroundColor: Colors.grey.withOpacity(0.5),
                            child: IconButton(
                              icon: Icon(Icons.shopping_cart,
                                  color: AppColors.primaryColororange),
                              onPressed: () {
                                Get.toNamed(AppRoutes.subscriptionCart);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                FadeInAnimation(
                  delay: const Duration(milliseconds: 150),
                  duration: const Duration(milliseconds: 600),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      '${'Welcome,'.tr} ${controller.userName.value.capitalizeFirst}!',
                      style: GoogleFonts.poppins(
                          fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                SlideInAnimation(
                  delay: const Duration(milliseconds: 250),
                  beginOffset: const Offset(0.0, 0.1),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ScaleInAnimation(
                            delay: const Duration(milliseconds: 300),
                            beginScale: 0.8,
                            child: Icon(Icons.calendar_month_rounded,
                                size: 40, color: AppColors.primaryColororange),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${'Choose Your Subscription Plan'.tr}',
                            style: GoogleFonts.poppins(
                                fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Gap(40),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            StaggeredAnimation(
                              index: 0,
                              baseDuration: const Duration(milliseconds: 500),
                              staggerDelay: const Duration(milliseconds: 100),
                              child: _typeCard('Standard', Colors.white, true,
                                  "Wholesome meals for everyday!", ""),
                            ),
                            Obx(() => StaggeredAnimation(
                                  index: 1,
                                  baseDuration:
                                      const Duration(milliseconds: 500),
                                  staggerDelay:
                                      const Duration(milliseconds: 100),
                                  child: _typeCard(
                                      'Premium',
                                      Colors.purple.shade600,
                                      controller.isPremiumEnabled.value,
                                      "Exclusively curated menus",
                                      "Available soon"),
                                )),
                          ]),
                    ],
                  ),
                ),
                // const SizedBox(height: 50),
              ],
            ),
          ),

          // Bottom Banner
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 200.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HoverAnimation(
                  onTap: () {
                    // // Handle contact us action
                    // shareToWhatsApp("Hi i need a custom subscription plan",
                    //     phoneNumber: "9384778907");
                  },
                  scaleAmount: 0.98,
                  child: Obx(
                    () => controller.isLoadingBanner.value
                        ? Shimmer.fromColors(
                            child: Container(
                              width: width,
                              height: 200,
                            ),
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                          )
                        : ScaleInAnimation(
                            delay: const Duration(milliseconds: 500),
                            beginScale: 0.95,
                            child: CarouselSlider(
                              options: CarouselOptions(
                                height: 100,
                                viewportFraction: 1.0,
                                autoPlay: true,
                                enlargeCenterPage: true,
                                onPageChanged: (index, reason) {
                                  controller.changeCarouselIndex(index);
                                },
                              ),
                              items: controller.banners.map((image) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return InkWell(
                                      onTap: () {
                                        // PayTabsUtils.initiatePayTabsPayment(
                                        //   amount: 100.0,
                                        //   orderId:
                                        //       'ORDER_${DateTime.now().millisecondsSinceEpoch}',
                                        //   description:
                                        //       'Food order from Eat At Home',
                                        //   context: context,
                                        // );
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 0.0),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          image: DecorationImage(
                                            image: CachedNetworkImageProvider(
                                                image),
                                            fit: BoxFit.fill,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 70.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HoverAnimation(
                  scaleAmount: 0.98,
                  onTap: () {
                    // Handle contact us action
                    shareToWhatsApp("Hi i need a custom subscription plan",
                        phoneNumber: "7397739811");
                  },
                  child: Container(
                    height: 120,
                    margin: const EdgeInsets.symmetric(horizontal: 0.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: AssetImage(
                            "assets/img/subscription/subscription_whatsapp.png"),
                        // image: CachedNetworkImageProvider(
                        //     image),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // child: Obx(
                  //   () => controller.isLoadingBanner.value
                  //       ? Shimmer.fromColors(
                  //           child: Container(
                  //             width: width,
                  //             height: 200,
                  //           ),
                  //           baseColor: Colors.grey[300]!,
                  //           highlightColor: Colors.grey[100]!,
                  //         )
                  //       : ScaleInAnimation(
                  //           delay: const Duration(milliseconds: 500),
                  //           beginScale: 0.95,
                  //           child: CarouselSlider(
                  //             options: CarouselOptions(
                  //               height: 100,
                  //               viewportFraction: 1.0,
                  //               autoPlay: true,
                  //               enlargeCenterPage: true,
                  //               onPageChanged: (index, reason) {
                  //                 controller.changeCarouselIndex(index);
                  //               },
                  //             ),
                  //             items: controller.banners.map((image) {
                  //               return Builder(
                  //                 builder: (BuildContext context) {
                  //                   return InkWell(
                  //                     onTap: () {
                  //                       // PayTabsUtils.initiatePayTabsPayment(
                  //                       //   amount: 100.0,
                  //                       //   orderId:
                  //                       //       'ORDER_${DateTime.now().millisecondsSinceEpoch}',
                  //                       //   description:
                  //                       //       'Food order from Eat At Home',
                  //                       //   context: context,
                  //                       // );
                  //                     },
                  //                     child: Container(
                  //                       margin: const EdgeInsets.symmetric(
                  //                           horizontal: 0.0),
                  //                       decoration: BoxDecoration(
                  //                         borderRadius:
                  //                             BorderRadius.circular(12),
                  //                         image: DecorationImage(
                  //                           image: CachedNetworkImageProvider(
                  //                               image),
                  //                           fit: BoxFit.fill,
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   );
                  //                 },
                  //               );
                  //             }).toList(),
                  //           ),
                  //         ),
                  // ),
                ),
              ),
            ),
          ),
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

  Widget _typeCard(
      String title, Color color, bool enabled, String desc, String desc2) {
    return GestureDetector(
      onTap: enabled
          ? () {
              Get.find<SubscriptionController>().selectedType.value = title;
              controller.fetchSubscriptionMeals().then((value) {
                Get.to(() => SubscriptionMealScreen());
              });
            }
          : null,
      child: Obx(() {
        final ctrl = Get.find<SubscriptionController>();
        final isSelected = ctrl.selectedType.value == title;
        return Card(
          color: Colors.white,
          child: Container(
            width: 150,
            height: 190,
            decoration: BoxDecoration(
              // color: enabled ? color : Colors.grey[300],
              color: enabled
                  ? AppColors.orangeColor1.withOpacity(0.1)
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(15),
              // boxShadow: [
              //   BoxShadow(
              //     color: Colors.black26,
              //     blurRadius: 10,
              //     offset: Offset(0, 5),
              //   ),
              // ],
              border: isSelected
                  ? Border.all(color: AppColors.primaryColororange, width: 2)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: enabled
                              ? AppColors.primaryColororange
                              : Colors.black,
                        ),
                      ),
                      Gap(8),
                      Text(
                        desc,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: enabled ? AppColors.text_color : Colors.grey,
                            fontWeight: FontWeight.w500),
                      ),
                      Gap(5),
                      if (desc2.isNotEmpty)
                        Text(
                          "(${desc2})",
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color:
                                  enabled ? AppColors.text_color : Colors.grey,
                              fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () {
                          controller.fetchSubscriptionMeals().then((value) {
                            Get.to(() => SubscriptionMealScreen());
                          });
                        },
                        child: Container(
                          height: 35,
                          width: 35,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: enabled
                                ? AppColors.primaryColororange.withOpacity(0.8)
                                : Colors.grey[300],
                          ),
                          child: Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      }),
    );
  }
}
