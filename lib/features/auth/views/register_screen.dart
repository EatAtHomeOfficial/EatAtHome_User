import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/web.dart';
import 'package:get/get.dart';
import '../../../core/controllers/auth_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_TextFormField.dart';

import '../../../core/utils/widgets/custom_buttons.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({Key? key}) : super(key: key);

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
          Positioned.fill(
            child: SingleChildScrollView(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.18),
                    Center(
                      child: Image.asset(
                        'assets/img/HOME-FOOD-LOGO1.png',
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Gap(30),
                    Gap(5),
                    CustomTextFormField(
                      controller: authController.registerPhoneController,
                      hintText: '${"Mobile Number".tr}',
                      prefixIcon: Icon(
                        Icons.phone_android,
                        color: AppColors.primaryColororange,
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          authController.validatePhoneNumber(value),
                      maxLength: 10,
                    ),
                    Gap(12),
                    CustomTextFormField(
                      controller: authController.referralCodeController,
                      hintText: 'Referral Code (Optional)'.tr,
                      prefixIcon: Icon(Icons.card_giftcard,
                          color: AppColors.primaryColororange),
                      keyboardType: TextInputType.text,
                    ),
                    Gap(20),
                    Obx(
                      () => CustomButton(
                        text: authController.isLoading.value
                            ? '${"Registering...".tr}'
                            : '${"Register".tr}',
                        onPressed: authController.isLoading.value
                            ? () {}
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  authController.register();
                                }
                              },
                      ),
                    ),
                    Gap(30),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: InkWell(
                        onTap: () {
                          Logger().i("Navigating to login");
                          Get.offAllNamed(AppRoutes.login);
                        },
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "${"Already have an account? ".tr}",
                                style: GoogleFonts.poppins(
                                  color: AppColors.text_color1,
                                ),
                              ),
                              TextSpan(
                                text: "${"Login Now".tr}",
                                style: GoogleFonts.poppins(
                                  color: AppColors.orangeColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }
}
