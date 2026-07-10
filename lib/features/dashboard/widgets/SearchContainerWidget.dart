import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/controllers/home_controller.dart';

class SearchHeaderWidget extends StatelessWidget {
  final HomeController controller;
  final VoidCallback onSearchTap;

  const SearchHeaderWidget({
    key,
    required this.controller,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// Search Area
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onSearchTap,
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: Color(0xff493829),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      "search_for_kitchens_or_foods".tr,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xff909090),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // const SizedBox(width: 10),

          /// Veg Mode
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "veg_mode".tr,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xff3F6B1F),
                ),
              ),
              const SizedBox(width: 0),
              // SvgPicture.asset(
              //   "assets/icons/ic_leaf.svg",
              //   width: 18,
              //   height: 18,
              // ),
              // const SizedBox(width: 8),
              Obx(
                () => FlutterSwitch(
                  width: 60,
                  height: 25,
                  borderRadius: 20,
                  padding: 2,
                  toggleSize: 20,

                  value: controller.toggleValue.value,
                  switchBorder: Border.all(color: const Color(0xff4A7720)),

                  showOnOff: true,

                  activeText: "VEG",
                  inactiveText: "VEG",

                  valueFontSize: 10,

                  activeTextFontWeight: FontWeight.w700,
                  inactiveTextFontWeight: FontWeight.w700,

                  activeColor: Colors.white,
                  inactiveColor: Colors.white,

                  activeToggleColor: const Color(0xff4A7720),
                  inactiveToggleColor: Colors.grey,

                  activeTextColor: const Color(0xff4A7720),
                  inactiveTextColor: Colors.grey,

                  // border: Border.all(
                  //   color: const Color(0xffE6E6E6),
                  // ),

                  onToggle: (value) {
                    controller.handleVegToggle(
                      context,
                      value,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
