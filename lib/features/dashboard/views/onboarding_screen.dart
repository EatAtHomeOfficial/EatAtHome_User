import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import 'package:gap/gap.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final introKey = GlobalKey<IntroductionScreenState>();

    final List<Map<String, dynamic>> pages = [
      {
        'image': 'assets/img/order_now.png',
        'title': 'order_now'.tr,
        'body': 'Home made foods delivered in 60 minutes.'.tr,
      },
      {
        'image': 'assets/img/order_later.png',
        'title': 'pre_order'.tr,
        'body': 'Schedule your orders for a hassle-free experience.'.tr,
      },
      {
        'image': 'assets/img/order_now.png',
        'title': 'subscription'.tr,
        'body': 'Flexible weekly and monthly plans.'.tr,
      },
      // {
      //  'image': 'assets/img/order_now.png',
      //   'title': 'Become a Home Chef',
      //   'body': 'Earn by sharing your culinary skills.',
      // },
    ];

    const pageDecoration = PageDecoration(
      bodyAlignment: Alignment.center,
      // imageAlignment: Alignment.center,
      bodyFlex: 3,
      imageFlex: 2,
      titleTextStyle: TextStyle(
        fontSize: 24.0,
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins',
      ),
      bodyTextStyle: TextStyle(
        fontSize: 16.0,
        fontFamily: 'Poppins',
      ),
      bodyPadding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      pageColor: Colors.white,
      imagePadding: EdgeInsets.zero,
    );

    return Center(
      child: IntroductionScreen(
        key: introKey,
        globalBackgroundColor: Colors.white,
        allowImplicitScrolling: true,
        autoScrollDuration: Get.testMode ? 0 : 3000,
        infiniteAutoScroll: Get.testMode ? false : true,
        pages: pages.map((page) {
          return PageViewModel(
            titleWidget: Text(
              page['title'],
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            bodyWidget: Column(
              children: [
                Text(
                  page['body'],
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.text_color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Gap(20),
                Image.asset(
                  page['image'],
                  height: 200,
                  width: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.error, size: 80),
                ),
              ],
            ),
            decoration: pageDecoration,
          );
        }).toList(),
        onDone: () {
          Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': 0});
          // Get.offNamed(AppRoutes.introduction);
        },
        onSkip: () {
          Get.offAllNamed(AppRoutes.dashboard, arguments: {'initialIndex': 0});
          // Get.offNamed(AppRoutes.introduction);
        },
        showSkipButton: true,
        skip: Text(
          'Skip'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.splashBackground,
          ),
        ),
        next: Icon(
          Icons.arrow_forward,
          color: AppColors.splashBackground,
        ),
        done: Text(
          'Done'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.splashBackground,
          ),
        ),
        curve: Curves.fastLinearToSlowEaseIn,
        controlsMargin: const EdgeInsets.all(16),
        controlsPadding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0),
        dotsDecorator: DotsDecorator(
          size: const Size(10.0, 10.0),
          color: AppColors.background,
          activeSize: const Size(22.0, 10.0),
          activeColor: AppColors.splashBackground,
          activeShape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(25.0)),
          ),
        ),
        dotsContainerDecorator: ShapeDecoration(
          gradient: LinearGradient(colors: [
            AppColors.primaryColororange,
            AppColors.primaryColorLiteorange
          ]),
          // color: Colors.black.withOpacity(0.7),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(30.0)),
          ),
        ),
      ),
    );
  }
}
