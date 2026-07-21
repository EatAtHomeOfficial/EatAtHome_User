import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

class KitchenOfferSection extends StatelessWidget {
  final KitchenController controller;

  const KitchenOfferSection({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.coupons.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
          ),
          SizedBox(
            height: 75,
            child: ListView.separated(
              // padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: controller.coupons.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, index) {
                final coupon = controller.coupons[index];
                return _couponCard(controller, coupon);
              },
            ),
          ),
          const SizedBox(height: 18),
          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
          ),
        ],
      );
    });
  }

  Widget _couponCard(
    KitchenController controller,
    dynamic coupon,
  ) {
    return Obx(() {
      final bool isApplied = controller.appliedCoupon.value?.id == coupon.id;

      return Container(
        width: 300,
        decoration: BoxDecoration(
          color: const Color(0xffF8F5EE),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //---------------------------------------
            // Left Icon
            //---------------------------------------

            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xffFEFEFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.local_offer_outlined,
                color: Colors.green,
                size: 18,
              ),
            ),

            const SizedBox(width: 14),

            //---------------------------------------
            // Center
            //---------------------------------------

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "DELIGHTS OFFER",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    coupon.code ?? "",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    "On orders above ₹${coupon.minOrder}",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            //---------------------------------------
            // Apply Button
            //---------------------------------------

            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: controller.isApplyingCoupon.value || isApplied
                        ? null
                        : () async {
                            await controller.applyCouponCode(
                              coupon,
                            );
                          },
                    child: AnimatedContainer(
                      duration: const Duration(
                        milliseconds: 250,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isApplied
                            ? const Color(0xffF4F8F1)
                            : AppColors.primaryColororange,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isApplied
                              ? const Color(0xff7CB342)
                              : AppColors.primaryColororange,
                        ),
                      ),
                      child: controller.isApplyingCoupon.value && !isApplied
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              children: [
                                if (isApplied)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 5),
                                    child: Icon(
                                      Icons.check_circle,
                                      size: 15,
                                      color: Colors.green,
                                    ),
                                  ),
                                Text(
                                  isApplied ? "Applied" : "Apply",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                    color:
                                        isApplied ? Colors.green : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      "Save ",
                      style: GoogleFonts.poppins(
                        color: AppColors.green1,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    CurrencyHelper.getCurrencySymbol(
                      width: 12,
                      height: 12,
                      color: AppColors.green1,
                    ),
                    Text(
                      "${coupon.discount}",
                      style: GoogleFonts.poppins(
                        color: AppColors.green1,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Obx(() {
  //     if (controller.coupons.isEmpty) {
  //       return const SizedBox.shrink();
  //     }

  //     final coupon = controller.appliedCoupon.value ?? controller.coupons.first;

  //     return Column(
  //       children: [
  //         Divider(
  //           color: Colors.grey.shade200,
  //           thickness: 1,
  //         ),
  //         // const Gap(10),
  //         Container(
  // decoration: BoxDecoration(
  //   color: const Color(0xffF8F5EE),
  //   borderRadius: BorderRadius.circular(12),
  // ),
  // padding: EdgeInsets.all(10),
  //           child: Row(
  //             children: [
  // Container(
  //   height: 42,
  //   width: 42,
  //   decoration: BoxDecoration(
  //     color: const Color(0xffFEFEFE),
  //     borderRadius: BorderRadius.circular(12),
  //   ),
  //   child: const Icon(
  //     Icons.local_offer_outlined,
  //     color: Colors.green,
  //     size: 18,
  //   ),
  // ),
  //               const Gap(14),
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  // Text(
  //   "FIRST ORDER OFFER",
  //   style: GoogleFonts.poppins(
  //     fontSize: 10,
  //     fontWeight: FontWeight.w600,
  //     color: Colors.green,
  //   ),
  // ),
  //                     const Gap(2),
  // Text(
  //   coupon.code ?? "",
  //   style: GoogleFonts.poppins(
  //     fontSize: 15,
  //     fontWeight: FontWeight.bold,
  //   ),
  // ),
  // const Gap(2),
  // Text(
  //   "On orders above ₹${coupon.minOrder}",
  //   style: GoogleFonts.poppins(
  //     fontSize: 10,
  //     color: Colors.grey,
  //   ),
  // ),
  //                   ],
  //                 ),
  //               ),
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.end,
  //                 children: [
  //                   Container(
  // padding: const EdgeInsets.symmetric(
  //   horizontal: 10,
  //   vertical: 6,
  // ),
  //                     decoration: BoxDecoration(
  //                         color: const Color(0xffF4F8F1),
  //                         borderRadius: BorderRadius.circular(20),
  //                         border: Border.all(
  //                           color: const Color(0xff7CB342),
  //                         )),
  //                     child: Row(
  //                       children: [
  //                         const Icon(
  //                           Icons.check_circle,
  //                           color: Colors.green,
  //                           size: 14,
  //                         ),
  //                         const Gap(4),
  //                         Text(
  //                           "Applied",
  //                           style: GoogleFonts.poppins(
  //                             color: Colors.green,
  //                             fontWeight: FontWeight.w600,
  //                             fontSize: 10,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   const Gap(6),
  //                   Text(
  //                     "Save ₹${coupon.discount}",
  // style: GoogleFonts.poppins(
  //   color: AppColors.green1,
  //   fontWeight: FontWeight.w600,
  //   fontSize: 12,
  // ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //         // const Gap(18),
  //         Divider(
  //           color: Colors.grey.shade200,
  //           thickness: 1,
  //         ),
  //       ],
  //     );
  //   });
  // }
}
