import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import 'cart_item_card.dart';
import 'cooking_instruction_card.dart';

class CartOrderCard extends StatelessWidget {
  final CartController controller;

  const CartOrderCard({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: [
              //------------------------------------
              // Header
              //------------------------------------

              Row(
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Your Order ",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text:
                              "(${controller.cartItems.length} item${controller.cartItems.length > 1 ? 's' : ''})",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {},
                    child: Text(
                      "Edit",
                      style: GoogleFonts.poppins(
                        color: const Color(0xffF97316),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),

              const Gap(10),

              //------------------------------------
              // Items
              //------------------------------------

              ...controller.cartItems.map(
                (item) => CartItemCard(
                  controller: controller,
                  item: item,
                ),
              ),

              const Gap(12),

              //------------------------------------
              // Cooking Instruction
              //------------------------------------

              CookingInstructionCard(
                controller: controller,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
