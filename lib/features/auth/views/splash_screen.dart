import 'package:flutter/material.dart';

import '../../../core/controllers/splash_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import 'package:get/get.dart';
import 'package:gap/gap.dart';

class Splash extends StatelessWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppColors appColors = Get.find();
     final SplashController _controller = Get.find<SplashController>();

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/img/HOME-FOOD-LOGO1.png',
                width: 150,
                fit: BoxFit.cover,
              ),
            ],
          ),
          Gap(20),
          CircularProgressIndicator(
            color: AppColors.loaderColor,
          ),
        ],
      ),
    );
  }
}
