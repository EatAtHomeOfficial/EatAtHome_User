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

class SubscriptionTypeScreen extends StatefulWidget {
  const SubscriptionTypeScreen({Key? key}) : super(key: key);

  @override
  State<SubscriptionTypeScreen> createState() => _SubscriptionTypeScreenState();
}

class _SubscriptionTypeScreenState extends State<SubscriptionTypeScreen> {
  final controller = Get.isRegistered<SubscriptionController>(
          tag: 'subscription')
      ? Get.find<SubscriptionController>(tag: 'subscription')
      : Get.put(SubscriptionController(), tag: 'subscription', permanent: true);
  // controller.fetchSubscriptionPlans();

  @override
  void initState() {
    super.initState();
    controller.fetchSubscriptionPlans();
  }

  @override
  Widget build(BuildContext context) {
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
                            locked: true,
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
                            phoneNumber: "9384778907");
                      },
                      child: CustomOrderCard(),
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
