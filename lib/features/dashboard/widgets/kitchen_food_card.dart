import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/data/models/home_model.dart';
import '../../../core/routes/app_router.dart';
import 'kitchen_food_item_card.dart';

class KitchenFoodCard extends StatelessWidget {
  final RestaurantElement restaurant;
  final Future<String>? kitchenDistanceFuture;
  final String deliveryTimeLabel;

  const KitchenFoodCard({
    key,
    required this.restaurant,
    this.kitchenDistanceFuture,
    required this.deliveryTimeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Get.toNamed(
          AppRoutes.kitchenDetail,
          arguments: {
            "kitchen_id": restaurant.id,
            "kitchen_distance_future": kitchenDistanceFuture,
          },
        );
      },
      child: Container(
        // margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Restaurant Name
            Text(
              restaurant.name ?? "",
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 20,
                color: const Color(0xff2A2018),
              ),
            ),

            const Gap(8),

            /// Rating Row
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Colors.orange,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  restaurant.rate ?? "4.5",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                kitchenDistanceFuture != null
                    ? Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          FutureBuilder<String>(
                            future: kitchenDistanceFuture,
                            builder: (context, snapshot) {
                              String txt;
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                txt = '...';
                              } else if (snapshot.hasError) {
                                txt = 'N/A';
                              } else {
                                txt = snapshot.data ?? 'N/A';
                              }
                              return Text(
                                txt,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant.preprationTime ?? 'N/A',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                const SizedBox(width: 6),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  deliveryTimeLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            /// Food Horizontal List
            if (restaurant.foods.isNotEmpty)
              SizedBox(
                height: 250,
                child: restaurant.foods.isEmpty
                    ? Center(
                        child: Text(
                          "No foods available",
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: restaurant.foods.length,
                        separatorBuilder: (_, __) => const Gap(10),
                        itemBuilder: (context, index) {
                          final food = restaurant.foods[index];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: KitchenFoodItemCard(
                              food: food,
                              restaurant: restaurant,
                            ),
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
