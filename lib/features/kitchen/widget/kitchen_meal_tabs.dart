import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/utils/constants/app_color_constants.dart';

class KitchenMealTabs extends StatelessWidget {
  final KitchenController controller;

  const KitchenMealTabs({
    key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.tabController == null || controller.tabDataList.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: Row(
            children: List.generate(
              controller.tabDataList.length,
              (index) => Expanded(
                child: _mealItem(
                  index,
                  controller.tabDataList[index],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _mealItem(
    int index,
    dynamic tab,
  ) {
    return AnimatedBuilder(
      animation: controller.tabController!,
      builder: (_, __) {
        final bool selected = controller.tabController!.index == index;

        return GestureDetector(
          onTap: () {
            controller.tabController!.animateTo(index);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryColororange : Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      _mealIcon(tab['name']),
                      height: 18,
                      width: 18,
                      // color: selected ? Colors.white : Colors.black87,
                    ),
                    // Icon(
                    //   _mealIcon(tab['name']),
                    //   size: 15,
                    //   color: selected ? Colors.white : Colors.black87,
                    // ),
                    Gap(5),
                    Text(
                      tab['name'],
                      style: GoogleFonts.poppins(
                          color: selected ? Colors.white : Colors.black87,
                          fontSize: 12),
                    ),
                  ],
                ),
                // const SizedBox(height: 4),

                const SizedBox(height: 2),
                Text(
                  tab['timing'],
                  style: GoogleFonts.poppins(
                    fontSize: 08,
                    color: selected ? Colors.white70 : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _mealIcon(String? name) {
    switch ((name ?? "").toLowerCase()) {
      case "breakfast":
        return "assets/img/tab_breakfast.png";

      case "lunch":
        return "assets/img/tab_lunch.png";

      case "snacks":
        return "assets/img/tab_snacks.png";

      case "dinner":
        return "assets/img/tab_dinner.png";

      default:
        return "assets/img/tab_breakfast.png";
    }
  }
}
