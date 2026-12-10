import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import '../../../core/controllers/auth_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_buttons.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({Key? key}) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _authController.startTimer();
  }

  @override
  void dispose() {
    _authController.stopTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final String mobileNumber = Get.arguments?['mobile_number'] ?? '';
    final String type = Get.arguments?['type'] ?? 'Login';
    debugPrint(
        'OTP Screen - Arguments: mobile_number=$mobileNumber, type=$type');
    final focusedBorderColor = AppColors.primaryColororange;
    const fillColor = Color.fromRGBO(243, 246, 249, 0);
    final borderColor = AppColors.text_color1;

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
        fontSize: 22,
        color: AppColors.primaryColororange,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            "assets/img/food_back.png",
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
            child: Form(
              key: authController.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  Gap(30),
                  Center(
                    child: Image.asset(
                      "assets/img/login_back.png",
                      fit: BoxFit.cover,
                      width: 150,
                      height: 150,
                    ),
                  ),
                  Gap(20),
                  Center(
                    child: Text(
                      "${"Verification code".tr}",
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Gap(10),
                  Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text:
                                "${"Your verification code has been delivered to your phone number: ".tr}",
                            style: GoogleFonts.poppins(
                              color: AppColors.text_color1,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: mobileNumber,
                            style: GoogleFonts.poppins(
                              color: AppColors.textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Gap(20),
                  Center(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Pinput(
                        length: 4,
                        controller: authController.pinController,
                        focusNode: authController.focusNode,
                        androidSmsAutofillMethod:
                            AndroidSmsAutofillMethod.smsUserConsentApi,
                        listenForMultipleSmsOnAndroid: true,
                        defaultPinTheme: defaultPinTheme,
                        separatorBuilder: (index) => Gap(30),
                        validator: (value) => authController.validateOtp(value),
                        hapticFeedbackType: HapticFeedbackType.lightImpact,
                        onCompleted: (pin) {
                          debugPrint('onCompleted: $pin');
                          if (authController.formKey.currentState!.validate()) {
                            authController.verifyOtp(mobileNumber, type);
                          }
                        },
                        onChanged: (value) {
                          debugPrint('onChanged: $value');
                        },
                        cursor: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 9),
                              width: 20,
                              height: 1,
                              color: focusedBorderColor,
                            ),
                          ],
                        ),
                        focusedPinTheme: defaultPinTheme.copyWith(
                          decoration: defaultPinTheme.decoration!.copyWith(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: focusedBorderColor),
                          ),
                        ),
                        submittedPinTheme: defaultPinTheme.copyWith(
                          decoration: defaultPinTheme.decoration!.copyWith(
                            color: fillColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: focusedBorderColor),
                          ),
                        ),
                        errorPinTheme: defaultPinTheme.copyBorderWith(
                          border: Border.all(color: Colors.redAccent),
                        ),
                      ),
                    ),
                  ),
                  Gap(30),
                  Obx(
                    () => CustomButton(
                      text: authController.isLoading.value
                          ? '${"Verifying...".tr}'
                          : '${"Verify".tr}',
                      onPressed: authController.isLoading.value
                          ? () {}
                          : () {
                              if (authController.formKey.currentState!
                                  .validate()) {
                                authController.verifyOtp(mobileNumber, type);
                              }
                            },
                    ),
                  ),
                  Gap(40),
                  Center(
                    child: Column(
                      children: [
                        Obx(
                          () => authController.timerCount.value > 0
                              ? Text(
                                  '${"Resend OTP in".tr} ${authController.getFormattedTimer()}',
                                  style: GoogleFonts.poppins(
                                    color: AppColors.text_color1,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              : SizedBox.shrink(),
                        ),
                        Obx(
                          () => authController.timerCount.value == 0
                              ? InkWell(
                                  onTap: () {
                                    authController.resendOtp(mobileNumber);
                                  },
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              "${"Don't you receive the OTP? ".tr}",
                                          style: GoogleFonts.poppins(
                                            color: AppColors.text_color1,
                                          ),
                                        ),
                                        TextSpan(
                                          text: "${"Resend OTP".tr}",
                                          style: GoogleFonts.poppins(
                                            color: AppColors.orangeColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
