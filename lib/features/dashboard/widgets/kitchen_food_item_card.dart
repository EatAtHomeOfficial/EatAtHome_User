import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/models/home_model.dart' show Food, RestaurantElement;
import '../../../core/routes/app_router.dart';

class KitchenFoodItemCard extends StatelessWidget {
  final Food food;
  final RestaurantElement restaurant;

  const KitchenFoodItemCard({
    key,
    required this.food,
    required this.restaurant,
  });

  @override
  Widget build(BuildContext context) {
    final image = food.media.isNotEmpty ? food.media.first.url ?? "" : "";

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Get.toNamed(
          AppRoutes.kitchenDetail,
          arguments: {
            "kitchen_id": restaurant.id,
          },
        );
      },
      child: SizedBox(
        width: 150,
        height: 180,
        child: Card(
          elevation: 2,
          margin: EdgeInsets.zero,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Image
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: image,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: Colors.grey.shade200,
                      ),
                      errorWidget: (_, __, ___) => Image.asset(
                        "assets/img/user.png",
                        width: double.infinity,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  /// Popular Badge
                  // Positioned(
                  //   left: 10,
                  //   top: 10,
                  //   child: Container(
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 10,
                  //       vertical: 4,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: const Color(0xff3D8B2C),
                  //       borderRadius: BorderRadius.circular(30),
                  //     ),
                  //     child: Text(
                  //       "Popular",
                  //       style: GoogleFonts.poppins(
                  //         color: Colors.white,
                  //         fontSize: 08,
                  //         fontWeight: FontWeight.w600,
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  /// Rating
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.08),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.orange,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant.rate ?? "4.5",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Food Name
                      Text(
                        food.name ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),

                      const Gap(4),

                      /// Restaurant Name
                      Text(
                        restaurant.name ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const Spacer(),

                      /// Price
                      Row(
                        children: [
                          const Icon(
                            Icons.currency_rupee,
                            size: 12,
                            color: Color(0xff2E7D32),
                          ),
                          Text(
                            "${food.price ?? 0}",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xff2E7D32),
                            ),
                          ),
                          // if (food.discountPrice != null &&
                          //     food.discountPrice!.isNotEmpty) ...[
                          //   const SizedBox(width: 8),
                          //   Text(
                          //     "₹${food.discountPrice}",
                          //     style: GoogleFonts.poppins(
                          //       fontSize: 13,
                          //       color: Colors.grey,
                          //       decoration: TextDecoration.lineThrough,
                          //     ),
                          //   ),
                          // ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
