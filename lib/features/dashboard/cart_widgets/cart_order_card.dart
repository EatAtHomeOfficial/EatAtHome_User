import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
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
                  // InkWell(
                  //   onTap: () {},
                  //   child: Text(
                  //     "Edit",
                  //     style: GoogleFonts.poppins(
                  //       color: const Color(0xffF97316),
                  //       fontWeight: FontWeight.w600,
                  //       fontSize: 14,
                  //     ),
                  //   ),
                  // ),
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
              // Pre-order slot selector
              //------------------------------------

              Obx(() {
                if (controller.deliverySlots.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5EC),
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(
                      color: const Color(0xFFF58220).withOpacity(0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 18,
                            color: Color(0xFFF58220),
                          ),
                          const Gap(8),
                          Text(
                            'Select pre order time'.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2B2118),
                            ),
                          ),
                        ],
                      ),
                      const Gap(10),
                      DropdownButtonFormField<String>(
                        value: controller.deliverySlots
                                .contains(controller.selectedPreOrderTime.value)
                            ? controller.selectedPreOrderTime.value
                            : null,
                        dropdownColor: AppColors.splashBackground,
                        alignment: Alignment.bottomCenter,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFF58220),
                        ),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            controller.changePreOrderTime(newValue);
                          }
                        },
                        items: controller.deliverySlots
                            .map<DropdownMenuItem<String>>((String time) {
                          return DropdownMenuItem<String>(
                            value: time,
                            child: Text(
                              time,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                        decoration: const InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0xFFF58220),
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0xFFF58220),
                              width: 1.6,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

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
