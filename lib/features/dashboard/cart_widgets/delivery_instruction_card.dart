import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/cart_controller.dart';

class DeliveryInstructionCard extends StatelessWidget {
  final CartController controller;

  const DeliveryInstructionCard({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(),
              const SizedBox(height: 14),
              _quickButtons(),
              const SizedBox(height: 14),
              _instructionField(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title() {
    return Row(
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          "Delivery Instructions",
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _quickButtons() {
    return Obx(() {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: controller.quickInstructions.map((e) {
          final selected = controller.selectedInstruction.value == e.id;

          return InkWell(
            onTap: () {
              controller.selectInstruction(e);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 05,
              ),
              decoration: BoxDecoration(
                color: selected ? const Color(0xffFFF3EB) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color:
                      selected ? const Color(0xffF97316) : Colors.grey.shade300,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    e.icon,
                    size: 14,
                    color: selected ? const Color(0xffF97316) : Colors.black87,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    e.title,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color:
                          selected ? const Color(0xffF97316) : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _instructionField() {
    return TextField(
      controller: controller.deliveryInstructionsController,
      maxLines: 2,
      onChanged: (value) {
        if (value.isNotEmpty &&
            value != "Leave at Door" &&
            value != "Ring Bell" &&
            value != "Call on Arrival") {
          controller.selectedInstruction.value = '';
        }
      },
      decoration: InputDecoration(
        hintText: "Add any special delivery instructions (optional)",
        filled: true,
        fillColor: const Color(0xffFAFAFA),
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
