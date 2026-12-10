import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

class FoodItemCard extends StatelessWidget {
  final dynamic kitchen;
  final Future<String>? kitchenDistanceFuture;

  const FoodItemCard({
    key,
    required this.kitchen,
    this.kitchenDistanceFuture,
  });

  @override
  Widget build(BuildContext context) {
    final image = kitchen.media.isNotEmpty ? kitchen.media.first.url ?? "" : "";

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Get.toNamed(
          AppRoutes.kitchenDetail,
          arguments: {
            "kitchen_id": kitchen.restaurantId,
          },
        );
      },
      child: SizedBox(
        width: 150,
        child: Card(
          elevation: 2,
          margin: EdgeInsets.zero,
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.fromARGB(255, 247, 247, 246),
                  Color.fromARGB(255, 239, 226, 205),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// IMAGE
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Image(
                        image: ResizeImage.resizeIfNeeded(
                          (150 * MediaQuery.devicePixelRatioOf(context)).ceil(),
                          null,
                          CachedNetworkImageProvider(image),
                        ),
                        width: double.infinity,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Image.asset(
                            "assets/img/no_food_available.png",
                            width: double.infinity,
                            height: 100,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Dish Name
                      Text(
                        kitchen.restaurant?.name ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),

                      const Gap(4),

                      /// Kitchen Name
                      Text(
                        kitchen.name ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const Gap(8),

                      /// Price
                      Row(
                        children: [
                          CurrencyHelper.getCurrencySymbol(
                            width: 14,
                            height: 14,
                            color: AppColors.green1,
                          ),
                          Text(
                            "${kitchen.price}",
                            style: GoogleFonts.poppins(
                              color: AppColors.green1,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
