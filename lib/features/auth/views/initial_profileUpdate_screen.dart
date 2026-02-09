import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import 'package:get/get.dart';
import '../../../core/controllers/auth_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_TextFormField.dart';
import '../../../core/utils/widgets/custom_buttons.dart';

class InitialProfileUpdate extends StatelessWidget {
  const InitialProfileUpdate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final _formKey = GlobalKey<FormState>();
    final String phoneNumber = Get.arguments?['mobile_number'] ?? '';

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
                    Gap(60),
                    InkWell(
                      onTap: () {
                        Get.back();
                      },
                      child: Image.asset(
                        "assets/img/left.png",
                        width: 30,
                        height: 30,
                      ),
                    ),
                    Gap(50),
                    Center(
                      child: Image.asset(
                        "assets/img/ic_kitchen.png",
                        fit: BoxFit.cover,
                        width: 220,
                        height: 220,
                      ),
                    ),
                    Center(
                      child: GradientText(
                        'Profile Settings',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                        ),
                        colors: [
                          AppColors.primaryColorLiteorange,
                          AppColors.primaryColororange,
                          AppColors.primaryColorLiteorange,
                        ],
                      ),
                    ),
                    Gap(20),
                    Text(
                      "${"Name".tr}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Gap(5),
                    CustomTextFormField(
                      controller: authController.nameController,
                      hintText: '${"Name".tr}',
                      prefixIcon: Icon(
                        Icons.person_2_outlined,
                        color: AppColors.primaryColororange,
                      ),
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '${"Please enter your name".tr}';
                        }
                        return null;
                      },
                    ),
                    Gap(15),
                    Text(
                      "${"Mobile Number".tr}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Gap(5),
                    CustomTextFormField(
                      hintText: '${"Mobile Number".tr}',
                      prefixIcon: Icon(
                        Icons.phone_android,
                        color: AppColors.primaryColororange,
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                          authController.validatePhoneNumber(value),
                      initialValue: phoneNumber,
                      enabled: false,
                    ),
                    Gap(15),
                    Text(
                      "${"Email (Optional)".tr}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Gap(5),
                    CustomTextFormField(
                      controller: authController.emailController,
                      hintText: '${"Email".tr}',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.primaryColororange,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value != null &&
                            value.isNotEmpty &&
                            !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(value)) {
                          return '${"Please enter a valid email".tr}';
                        }
                        return null;
                      },
                    ),
                    Gap(30),
                    Obx(
                      () => CustomButton(
                        text: authController.isLoading.value
                            ? '${"Updating...".tr}'
                            : '${"Continue".tr} ',
                        onPressed: authController.isLoading.value
                            ? () {}
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  authController.updateProfile();
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
