import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/home_controller.dart';
import '../../../core/data/services/location_service.dart';

class DeliveryLocationCard extends StatelessWidget {
  final HomeController controller;
  final LocationService locationService;
  final VoidCallback? onTap;

  const DeliveryLocationCard({
    key,
    required this.controller,
    required this.locationService,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 0,
          vertical: 12,
        ),

        // decoration: BoxDecoration(
        //   color: const Color(0xFFFFF4E4),
        //   borderRadius: BorderRadius.circular(18),
        // ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            /// Location Icon
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: Color(0xFFF46A1A),
                size: 24,
              ),
            ),

            const SizedBox(width: 5),

            /// Location Details
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Locality Name
                Obx(() {
                  final locality = controller.selectedLocality.value.isNotEmpty
                      ? controller.selectedLocality.value
                      : locationService.currentLocality.value;

                  return Text(
                    locality,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2C2C2C),
                    ),
                  );
                }),

                const SizedBox(height: 2),

                /// Delivery Address
                Obx(() {
                  final address = controller.selectedAddress
                              .value?['fullAddress']?.isNotEmpty ==
                          true
                      ? controller.selectedAddress.value!['fullAddress']
                      : locationService.currentAddress.value;

                  return SizedBox(
                    width: 120,
                    child: Text(
                      "Delivering to $address",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF5C8A2D),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // const SizedBox(width: 8),

            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF3E3E3E),
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}
