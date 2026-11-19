import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/utils/currency_helper.dart';

class CheckoutBottomBar extends StatelessWidget {
  final CartController controller;

  const CheckoutBottomBar({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.cartItems.isEmpty) {
        return const SizedBox.shrink();
      }

      return Material(
        color: Colors.transparent,
        child: Container(
          height: 96,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 08,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.08),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              /// Total
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CurrencyAmount(
                      amount: controller.displayTotal.toString(),
                      iconSize: 20,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Total Payable",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                height: 52,
                width: 1,
                color: Colors.grey.shade300,
              ),

              const SizedBox(width: 18),

              /// ETA
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Estimated Delivery",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.enjoy.value == 2 &&
                              controller.selectedPreOrderTime.value.isNotEmpty
                          ? controller.selectedPreOrderTime.value
                          : "60 to 75 Mins",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xff2E7D32),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 18),

              /// Button
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: controller.isUpdatingRewards.value ||
                            controller.isLoading.value ||
                            controller.rewardsNeedRefresh.value
                        ? null
                        : () => controller.initiatePayment(context),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xffFF6A00),
                            Color(0xffFF4D00),
                          ],
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Place Order",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
