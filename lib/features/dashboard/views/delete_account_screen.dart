import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';

import '../../../core/data/services/api_service.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_TextFormField.dart';
import '../../../core/utils/widgets/custom_buttons.dart';
import 'package:get/get.dart';
import '../../../core/utils/notification_helper.dart';

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({Key? key}) : super(key: key);

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final logger = Logger();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Get.find<ApiService>();
    final storageService = Get.find<StorageService>();
    // Email validation regex
    String? validateEmail(String? value) {
      if (value == null || value.isEmpty) {
        return 'Please enter your email';
      }
      final emailRegex =
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(value)) {
        return 'Please enter a valid email address';
      }
      return null;
    }

    // Handle API call and response
    Future<void> deleteAccount() async {
      try {
        final response =
            await apiService.deleteAccount(email: _emailController.text);
        if (response != null && (response['success'] == true)) {
          // Clear user data
          await storageService.removeUserToken();
          await storageService.removeUserId();
          await storageService.removeCurrentKitchenId();
          await storageService.removeUserProfile();
          // Reset Freshchat user
          Freshchat.resetUser();
          logger.i(
              'Account deleted successfully for email: ${_emailController.text}');
          Get.offAllNamed(AppRoutes.dashboard);
        } else {
          final errorMessage =
              response?['message'] ?? 'Failed to delete account';
          logger.e('Failed to delete account: $errorMessage');
          NotificationHelper.show('Error', errorMessage);
        }
      } catch (e) {
        logger.e('Error deleting account: $e');
        NotificationHelper.show(
            'Error', 'An error occurred while deleting the account');
      }
    }

    // Show confirmation dialog
    void showConfirmationDialog() {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.splashBackground,
          title:
              Text('Confirm Delete', style: GoogleFonts.poppins(fontSize: 18)),
          content: Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: GoogleFonts.poppins(color: AppColors.primary)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await deleteAccount();
              },
              child: Text('Confirm',
                  style: GoogleFonts.poppins(color: Colors.red)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "User Account",
          style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary),
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 18, vertical: 10),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: SvgPicture.asset(
                    "assets/img/ic_delete_user.svg",
                    height: 300,
                    width: 300,
                    // fit: BoxFit.fill,
                  ),
                ),
                Gap(10),
                Text(
                  "Enter your current mail id which you want to delete ",
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor),
                ),
                Gap(20),
                CustomTextFormField(
                  hintText: "Enter your email",
                  controller: _emailController,
                  prefixIcon: const Icon(Icons.email),
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                ),
                Gap(30),
                CustomButton(
                    text: "Delete Account",
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        showConfirmationDialog();
                      }
                    })
              ],
            ),
          ),
        ),
      ),
    );
  }
}
