import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';
import '../../../../core/utils/constants/app_color_constants.dart';
import 'kitchen_offer_section.dart';

class KitchenInfoSection extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;

  const KitchenInfoSection({
    key,
    required this.controller,
    required this.kitchen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        12,
        22,
        12,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //----------------------------------------
          // Title Row
          //----------------------------------------

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          kitchen.name ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Gap(6),
                        Image.asset(
                          "assets/img/kitchenDetail_tick_icon.png",
                          width: 30,
                          height: 30,
                        ),
                      ],
                    ),
                    const Gap(05),
                    Container(
                      // width: 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 1,
                      ),
                      // decoration: BoxDecoration(
                      //   color: const Color(0xffFFF2EA),
                      //   borderRadius: BorderRadius.circular(30),
                      // ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            "assets/img/kitchenTag_icon.png",
                            width: 20,
                            height: 20,
                          ),
                          SizedBox(
                            width: 200,
                            child: Text(
                              kitchen.description ?? "Kerala Home Food",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: Colors.black38,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),
              _ratingSection(),
            ],
          ),

          const Gap(10),

          //----------------------------------------
          // Feature Row
          //----------------------------------------

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: feature(Icons.restaurant, "Home Chef",
                    AppColors.primaryColororange),
              ),
              divider(),
              Expanded(
                child: feature(Icons.verified_user_outlined, "Verified Kitchen",
                    const Color.fromARGB(255, 6, 97, 9)),
              ),
              divider(),
              Expanded(
                child: feature(
                    Icons.check_circle_outline_sharp,
                    Image.asset(
                      "assets/img/fssai_logo.png",
                      width: 35,
                      height: 20,
                    ),
                    Colors.transparent),
              ),
            ],
          ),

          // const Gap(22),

          //----------------------------------------
          // Offer
          //----------------------------------------

          KitchenOfferSection(
            controller: controller,
          ),
        ],
      ),
    );
  }

  Widget divider() {
    return Container(
      width: 1,
      height: 18,
      color: Colors.grey.shade300,
    );
  }

  Widget feature(IconData icon, dynamic text, Color? color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: text is String ? color : Colors.black),
        const Gap(5),
        if (text is String)
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        else
          text,
        // Flexible(
        //   child: Text(
        //     text,
        //     overflow: TextOverflow.ellipsis,
        //     style: GoogleFonts.poppins(
        //       fontSize: 10,
        //       fontWeight: FontWeight.w500,
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _ratingSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 08,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primaryColororange,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.star,
                color: AppColors.primaryColororange,
                size: 12,
              ),
              const Gap(6),
              Text(
                kitchen.rate ?? "4.9",
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const Gap(6),
        Text(
          "(126 Reviews)",
          style: GoogleFonts.poppins(
            fontSize: 08,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
