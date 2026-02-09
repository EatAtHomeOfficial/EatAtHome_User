import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_buttons.dart';

class PaymentFailureScreen extends StatelessWidget {
  const PaymentFailureScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments ?? {};
    final errorMessage = arguments['errorMessage'] ?? 'Payment failed';
    final orderId = arguments['orderId'] ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment Failed',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        backgroundColor: AppColors.background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Payment Failed',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Error: $errorMessage\nOrder ID: $orderId',
              style: GoogleFonts.poppins(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            CustomButton(
              text: 'Try Again',
              onPressed: () => Get.back(),
            ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Back to Home',
              onPressed: () => Get.offAllNamed(AppRoutes.dashboard),
            ),
          ],
        ),
      ),
    );
  }
}