import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/data/models/couponList_model.dart' show Datum;

class CouponItemWidget extends StatelessWidget {
  final Datum coupon;
  final CartController controller;

  const CouponItemWidget({
    key,
    required this.coupon,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final applied =
        coupon.isApplied || controller.couponId.value == coupon.id.toString();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: applied ? Colors.green : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  coupon.code ?? "",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              applied
                  ? OutlinedButton.icon(
                      onPressed: () async {
                        await controller.removeCoupon();

                        await controller.fetchCart();

                        await controller.fetchCoupons();
                      },
                      icon: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.red,
                      ),
                      label: Text(
                        "Remove",
                        style: GoogleFonts.poppins(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(
                          color: Colors.red,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: () async {
                        await controller.applyCouponCode(coupon.code ?? "");

                        await controller.fetchCart();

                        await controller.fetchCoupons();
                      },
                      child: const Text(
                        "APPLY",
                      ),
                    ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            coupon.description ?? "",
            style: GoogleFonts.poppins(
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 11,
              ),
              children: [
                const TextSpan(text: "Minimum order "),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child:
                      Icon(Icons.currency_rupee, size: 11, color: Colors.grey),
                ),
                TextSpan(text: "${coupon.minOrder ?? 0}"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
