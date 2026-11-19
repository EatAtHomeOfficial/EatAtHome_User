import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/utils/currency_helper.dart';

class BillSummaryCard extends StatelessWidget {
  final CartController controller;

  const BillSummaryCard({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Obx(
          () => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.grey.shade200,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                /// Header
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Bill Summary",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _row(
                  "Subtotal",
                  controller.subtotal.value,
                ),

                const SizedBox(height: 12),

                _deliveryFeeRow(controller),

                const SizedBox(height: 12),

                _platformFee(),
                const SizedBox(height: 12),

                _row(
                  "Taxes",
                  controller.taxAmount.value,
                ),

                if (controller.couponAmount.value > 0) ...[
                  const SizedBox(height: 12),
                  _row(
                    "Coupon Discount",
                    -controller.couponAmount.value,
                    valueColor: Colors.green.shade700,
                    titleColor: Colors.green.shade700,
                  ),
                ],

                if (controller.rewardDiscount > 0) ...[
                  const SizedBox(height: 12),
                  _row('Reward Points Discount', -controller.rewardDiscount,
                      valueColor: Colors.green.shade700,
                      titleColor: Colors.green.shade700),
                ],
                const SizedBox(height: 18),

                Divider(
                  color: Colors.grey.shade300,
                  thickness: 1,
                ),

                const SizedBox(height: 18),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Total",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Inclusive of all taxes",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CurrencyAmount(
                      amount: controller.displayTotal.toString(),
                      iconSize: 26,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _platformFee() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(
                "Platform Fee",
                style: GoogleFonts.poppins(
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.info_outline,
                size: 16,
                color: Colors.grey.shade600,
              ),
            ],
          ),
        ),
        CurrencyAmount(
          amount: controller.kitchenChargeAmount.value.toStringAsFixed(0),
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _deliveryFeeRow(CartController controller) {
    final actualCharge = controller.actualDeliveryCharge.value;
    final displayedCharge = controller.porterDeliveryCharge.value;
    final hasCutoff =
        actualCharge != null && actualCharge != displayedCharge.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row("Delivery Fee", displayedCharge),
        if (hasCutoff) ...[
          const SizedBox(height: 4),
          CurrencyAmount(
            amount: actualCharge.toString(),
            iconSize: 13,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade600,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(
    String title,
    double amount, {
    Color? valueColor,
    Color? titleColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: titleColor ?? Colors.black87,
            ),
          ),
        ),
        CurrencyAmount(
          amount: amount < 0
              ? "-${amount.abs().toStringAsFixed(0)}"
              : amount.toStringAsFixed(0),
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
