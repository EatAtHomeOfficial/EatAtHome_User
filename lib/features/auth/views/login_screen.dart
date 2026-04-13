import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/web.dart';

import '../../../core/controllers/auth_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_TextFormField.dart';
import '../../../core/utils/widgets/custom_buttons.dart';
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final _formKey = GlobalKey<FormState>();

    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/img/food_back.png",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap(100),
                    Center(
                      child: Image.asset(
                        'assets/img/HOME-FOOD-LOGO1.png',
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Gap(100),
                    Text(
                      "${"OTP Verification".tr}",
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    Gap(10),
                    Text(
                      "${"Enter your phone number to receive a one-time password(OTP)".tr}",
                      style: GoogleFonts.poppins(
                          color: AppColors.text_color1,
                          fontSize: 14,
                          fontWeight: FontWeight.w500),
                    ),
                    Gap(10),
                    Text(
                      "${"Phone Number".tr}",
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    Gap(5),
                    CustomTextFormField(
                      controller: authController.phoneController,
                      hintText: '${"Mobile Number".tr}',
                      prefixIcon: Icon(Icons.phone_android,
                          color: AppColors.primaryColororange),
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          authController.validatePhoneNumber(value),
                      maxLength: 10,
                    ),
                    Gap(60),
                    Obx(() => CustomButton(
                          text: authController.isLoading.value
                              ? '${"Loading...".tr}'
                              : '${"Continue".tr}',
                          onPressed: authController.isLoading.value
                              ? () {}
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    authController.login();
                                  }
                                },
                        )),
                    Gap(20),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: InkWell(
                        onTap: () {
                          Logger().i("getting resgister");
                          Get.offAllNamed(AppRoutes.register);
                        },
                        child: RichText(
                            text: TextSpan(children: [
                          TextSpan(
                              text: "${"Don't have an account? ".tr}",
                              style: GoogleFonts.poppins(
                                  color: AppColors.text_color1)),
                          TextSpan(
                              text: "${"Register Now".tr}",
                              style: GoogleFonts.poppins(
                                  color: AppColors.orangeColor,
                                  fontWeight: FontWeight.w500))
                        ])),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
