import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/utils/constants/app_color_constants.dart';
import '../../../../core/utils/currency_helper.dart';

class KitchenBottomCart extends StatelessWidget {
  final KitchenController controller;

  const KitchenBottomCart({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExclusiveKitchen = Get.arguments?['is_exclusive'] == true;
      final deliveryTime = controller.order_preorder.value == 1 &&
              !isExclusiveKitchen
          ? "3 hrs"
          : "60 to 75 Mins";
      final bool shouldShow = controller.totalItems.value > 0 ||
          controller.isAddingToCart.value ||
          controller.showGoToCart.value;

      if (!shouldShow) {
        return const SizedBox.shrink();
      }

      return Positioned(
        left: 10,
        right: 10,
        bottom: 16,
        child: SafeArea(
          child: Material(
            color: Colors.transparent,
            elevation: 10,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  //-----------------------------------------
                  // Left Section
                  //-----------------------------------------

                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "${controller.totalItems.value} Items •",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 3),
                            CurrencyAmount(
                              amount: controller.cartTotal.toStringAsFixed(0),
                              iconSize: 14,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const Gap(3),
                        controller.totalSavings > 0
                            ? CurrencyAmount(
                                amount:
                                    "${controller.totalSavings.toStringAsFixed(0)} saved",
                                iconSize: 10,
                                style: GoogleFonts.poppins(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                ),
                              )
                            : Text(
                                "Ready to checkout",
                                style: GoogleFonts.poppins(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 10,
                                ),
                              ),
                      ],
                    ),
                  ),

                  //-----------------------------------------
                  // Divider
                  //-----------------------------------------

                  Container(
                    width: 1,
                    height: 46,
                    color: Colors.grey.shade300,
                  ),

                  const Gap(10),

                  //-----------------------------------------
                  // Delivery Time
                  //-----------------------------------------

                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Estimated Delivery",
                          style: GoogleFonts.poppins(
                            fontSize: 08,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const Gap(2),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              color: AppColors.primaryColororange,
                              size: 10,
                            ),
                            const Gap(4),
                            Expanded(
                              child: Text(
                                deliveryTime,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Gap(12),

                  //-----------------------------------------
                  // View Cart Button
                  //-----------------------------------------

                  SizedBox(
                    height: 35,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColororange,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: controller.isAddingToCart.value
                          ? null
                          : () async {
                              await controller.addToCart();
                            },
                      child: controller.isAddingToCart.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              children: [
                                Text(
                                  "View Cart",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const Gap(6),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
