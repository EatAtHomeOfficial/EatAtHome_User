import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/utils/currency_helper.dart';
import 'coupon_bottom_sheet.dart';

class CartCouponCard extends StatelessWidget {
  final CartController controller;

  const CartCouponCard({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Obx(() {
          final applied = controller.couponAmount.value > 0;

          return InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => CouponBottomSheet(
                  controller: controller,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xffFFF5EC),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.discount_outlined,
                      color: Color(0xffF97316),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          applied ? "Coupon Applied" : "Apply Coupon",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        applied
                            ? CurrencyAmount(
                                amount:
                                    "${controller.couponAmount.value.toStringAsFixed(0)} Discount Applied",
                                iconSize: 12,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.green,
                                ),
                              )
                            : Text(
                                "View available offers",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                      ],
                    ),
                  ),
                  if (applied)
                    TextButton(
                      onPressed: () async {
                        await controller.removeCoupon();
                        await controller.fetchCoupons();
                      },
                      child: Text(
                        "Remove",
                        style: GoogleFonts.poppins(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const Icon(Icons.chevron_right),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
