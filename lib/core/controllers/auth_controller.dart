import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart';

import '../data/models/otp_model.dart';
import '../data/services/api_service.dart';
import '../data/services/connectivity_service.dart';
import '../data/services/storage_service.dart';
import '../routes/app_router.dart';
import '../utils/constants/app_color_constants.dart';
import '../utils/widgets/custom_buttons.dart';
import '../utils/notification_helper.dart';

class AuthController extends GetxController {
  final TextEditingController referralCodeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController registerPhoneController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final ApiService apiService = Get.find<ApiService>();
  final StorageService storageService = Get.find<StorageService>();
  final ConnectivityService connectivityService =
      Get.find<ConnectivityService>();
  var isLoading = false.obs;

  void _showApiErrorSnackbar(Object error) {
    if (error is DioException && error.response?.data != null) {
      return;
    }
    NotificationHelper.show('Error', ApiService.getErrorMessage(error));
  }

  //otp
  final TextEditingController pinController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var timerCount = 120.obs; // 2 minutes in seconds
  Timer? _timer;
  final GetStorage _storage = GetStorage();

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  String getFormattedTimer() {
    int minutes = timerCount.value ~/ 60;
    int seconds = timerCount.value % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void startTimer() {
    timerCount.value = 120;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (timerCount.value > 0) {
        timerCount.value--;
      } else {
        timer.cancel();
      }
    });
  }

  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a phone number';
    }
    if (!RegExp(r'^\d{10}$').hasMatch(value)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter the OTP';
    }
    if (!RegExp(r'^\d{4}$').hasMatch(value)) {
      return 'Please enter a valid 4-digit OTP';
    }
    return null;
  }

  Future<void> login() async {
    if (!await connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }

    try {
      isLoading.value = true;
      final response = await apiService.login(phone: phoneController.text);
      Logger().d(response);

      if (response != null) {
        Logger().d(response);
        Get.toNamed(AppRoutes.otp, arguments: {
          "mobile_number": phoneController.text,
          "type": "Login",
        });
      }
    } catch (e) {
      Logger().e('Login error: ${e.toString()}');
      _showApiErrorSnackbar(e);
      // Get.snackbar('Error', 'Failed to send OTP: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  //verifyOtp

  Future<void> verifyOtp(String phone, String type) async {
    if (!await connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }

    try {
      isLoading.value = true;
      Map<String, dynamic>? response;
      if (type == "Login") {
        response = await apiService.verifyLoginOtp(
          phone: phone,
          code: pinController.text,
        );
      } else {
        response = await apiService.verifyRegisterOtp(
          phone: phone,
          code: pinController.text,
        );
      }

      if (response != null) {
        final otpResponse = OtpResponse.fromJson(response);
        Logger().i(
            "OTP Response success: ${otpResponse.success}, type: $type, apiToken: ${otpResponse.data?.apiToken}");
        if (otpResponse.success == true && otpResponse.data?.apiToken != null) {
          // await storageService.setUserToken(otpResponse.data!.apiToken!);
          storageService.saveUserToken(otpResponse.data!.apiToken!);
          //  Logger().i("userId===>${}");
          // Store user_id if present in response
          if (response['data']?['id'] != null) {
            // await _storage.write('user_id', response['data']['user_id']);
            storageService.saveUserId(otpResponse.data!.id!);
            storageService.saveUserProfile({
              "user_name": otpResponse.data!.name,
              "user_email": otpResponse.data!.email,
              "user_mobile_number":
                  otpResponse.data!.customFields!.phone!.value,
              "user_address": otpResponse.data!.customFields!.address!.value
            });
          }
          // Get.snackbar('${"Success".tr}', '${"OTP verified successfully".tr}');
          // Get.offAllNamed(AppRoutes.addAddress)!.then((value){
          //   Logger().d("Returned from address screen");
          // });
          Logger().i(
              "type===>$type, Comparing with 'Registration': ${type == "Registration"}");
          if (type.trim() == "Registration") {
            Logger().i("Navigating to initial profile");
            Get.offAllNamed(AppRoutes.initialProfile, arguments: {
              "mobile_number": phone,
            });
          } else {
            Logger().i("Navigating to introduction");
            // Get.offAllNamed(AppRoutes.introduction);
            Get.offAllNamed(AppRoutes.dashboard,
                arguments: {'initialIndex': 0});
          }
        } else {
          NotificationHelper.show(
              'Error', otpResponse.message ?? 'Failed to verify OTP');
          Logger().e(
              "OTP verification failed: success=${otpResponse.success}, apiToken=${otpResponse.data?.apiToken}");
        }
      }
    } catch (e) {
      Logger().e('OTP verification error: ${e.toString()}');
      _showApiErrorSnackbar(e);
      // Get.snackbar('Error', 'Failed to verify OTP: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp(String phone) async {
    if (!await connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }

    try {
      isLoading.value = true;
      final response = await apiService.resendOtp(phone: phone);

      if (response != null) {
        NotificationHelper.show('Success', 'OTP resent successfully');
        startTimer();
      }
    } catch (e) {
      Logger().e('Resend OTP error: ${e.toString()}');
      _showApiErrorSnackbar(e);
      // Get.snackbar('Error', 'Failed to resend OTP: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

//register
  Future<void> register() async {
    if (!await connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }
    final deviceToken = _storage.read('device_token');
    if (deviceToken == null) {
      NotificationHelper.show('Error', 'Device token not available');
      return;
    }

    try {
      isLoading.value = true;

      final response = await apiService.register(
        phone: registerPhoneController.text,
        referralCode: referralCodeController.text.trim(),
        deviceToken: deviceToken,
        // deviceToken,
      );

      if (response != null) {
        Logger().d(response);
        final args = {
          "mobile_number": registerPhoneController.text,
          "type": "Registration",
        };
        Logger().i("Register successful, navigating to OTP with args: $args");
        Get.toNamed(AppRoutes.otp, arguments: args);
      }
    } catch (e) {
      Logger().e('Register error: ${e.toString()}');
      _showApiErrorSnackbar(e);
      // Get.snackbar('Error', 'Failed to register: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile() async {
    if (!await connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }

    final userId = storageService.getUserId();
    final apiToken = storageService.getUserToken();
    if (userId == null || apiToken == null) {
      NotificationHelper.show('Error', 'User ID or API token not available');
      return;
    }

    try {
      isLoading.value = true;
      final response = await apiService.updateProfile(
        userId: userId.toString(),
        apiToken: apiToken,
        name: nameController.text,
        email: emailController.text,
        phone: registerPhoneController.text,
      );

      if (response != null) {
        Logger().d("initial profile response === > $response");
        storageService.saveUserProfile({
          "user_name": response['data']['name'],
          "user_email": response['data']['email'],
          "user_mobile_number":
              response['data']['custom_fields']['phone']['value'] ?? "",
          "user_address":
              response['data']['custom_fields']['address']['value'] ?? ""
        });
        Get.dialog(
          AlertDialog(
            backgroundColor: AppColors.splashBackground,
            surfaceTintColor: AppColors.splashBackground,
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(15),
                        child: Image.asset(
                          "assets/img/ic_sucess.png",
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(height: 24),
                      Text(
                        '${"Success!".tr}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        '${"Congratulations! You have been successfully authenticated".tr}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 40),
                      CustomButton(
                          text: "${"Continue".tr}",
                          onPressed: () {
                            // Get.offAllNamed(AppRoutes.introduction);
                            Get.offAllNamed(AppRoutes.dashboard,
                                arguments: {'initialIndex': 0});
                          })
                    ],
                  ),
                ),
              ),
            ],
          ),
          barrierDismissible: false,
        );
      }
    } catch (e) {
      Logger().e('Profile update error: ${e.toString()}');
      _showApiErrorSnackbar(e);
      // Get.snackbar('Error', 'Failed to update profile: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    referralCodeController.dispose();
    phoneController.dispose();
    registerPhoneController.dispose();
    nameController.dispose();
    emailController.dispose();
    pinController.dispose();
    focusNode.dispose();
    _timer?.cancel();
    super.onClose();
  }
}
