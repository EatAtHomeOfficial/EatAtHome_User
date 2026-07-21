import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';
import '../../../../core/utils/constants/app_color_constants.dart';

class VegNonVegSection extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;

  const VegNonVegSection({
    key,
    required this.controller,
    required this.kitchen,
  });

  @override
  Widget build(BuildContext context) {
    /// Hide if kitchen is pure veg
    if (kitchen.isVeg == "1") {
      return const SizedBox.shrink();
    }

    return Obx(() {
      final bool vegSelected = controller.isVeg.value;

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(
          16,
          0,
          16,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: _button(
                title: "VEG",
                color: Colors.green,
                selected: vegSelected,
                onTap: () {
                  controller.toggleVegNonVeg(true);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _button(
                title: "NON-VEG",
                color: Colors.deepOrange,
                selected: !vegSelected,
                onTap: () {
                  controller.toggleVegNonVeg(false);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _button({
    required String title,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 28,
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(08),
          border: Border.all(
            color: color,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 12,
              width: 12,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? Colors.white : color,
                ),
              ),
              child: Center(
                child: Container(
                  height: 6,
                  width: 6,
                  color: selected ? Colors.white : color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
