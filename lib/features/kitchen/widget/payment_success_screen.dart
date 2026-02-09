import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/custom_buttons.dart';


class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments ?? {};
    final transactionId = arguments['transactionId'] ?? 'N/A';
    final orderId = arguments['orderId'] ?? 'N/A';
    final amount = arguments['amount']?.toString() ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment Successful',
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
              'Thank you for your payment!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Transaction ID: $transactionId\nOrder ID: $orderId\nAmount: $amount SAR',
              style: GoogleFonts.poppins(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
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