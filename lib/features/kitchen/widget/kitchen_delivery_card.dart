import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/currency_helper.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';
import '../../../../core/utils/constants/app_color_constants.dart';

class KitchenDeliveryCard extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;

  const KitchenDeliveryCard({
    key,
    required this.controller,
    required this.kitchen,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final timing = controller.getCurriesAndSidesTiming();

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //-------------------------------------------------
              // First Row
              //-------------------------------------------------

              Row(
                children: [
                  Expanded(
                    child: _infoTile(
                      icon: Icons.timer_outlined,
                      title: kitchen.preprationTime ?? "--",
                      subtitle: "Preparation",
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey.shade300,
                  ),
                  Expanded(
                    child: _infoTile(
                      icon: Icons.delivery_dining,
                      title: null,
                      titleWidget: const CurrencyAmount(amount: "30"),
                      subtitle: "Delivery Fee",
                    ),
                  ),
                ],
              ),

              const Gap(16),

              //-------------------------------------------------
              // Curries & Sides
              //-------------------------------------------------

              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  if (controller.isCurriesAndSidesSelected.value) {
                    controller.deselectCurriesAndSides();
                  } else {
                    controller.selectCurriesAndSides();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: controller.isCurriesAndSidesSelected.value
                        ? AppColors.green1
                        : AppColors.primaryColororange,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.restaurant_menu,
                        color: Colors.white,
                        size: 20,
                      ),
                      const Gap(10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Curries & Sides",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              timing,
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Icon(
                          controller.isCurriesAndSidesSelected.value
                              ? Icons.check_circle
                              : Icons.arrow_forward_ios,
                          key: ValueKey(
                              controller.isCurriesAndSidesSelected.value),
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _infoTile({
    required IconData icon,
    String? title,
    Widget? titleWidget,
    required String subtitle,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primaryColororange,
          size: 22,
        ),
        const Gap(10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleWidget ??
                  Text(
                    title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
