import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/controllers/kitchenDetail_controller.dart';
import '../../../core/data/models/kitchen_detailBy_category.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';

class BottomSheetContent extends StatelessWidget {
  final The9 item;
  final KitchenController controller;
  final String categoryId;

  const BottomSheetContent({
    Key? key,
    required this.item,
    required this.controller,
    required this.categoryId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full-width image
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: item.media.isNotEmpty
                    ? ResizeImage.resizeIfNeeded(
                        (MediaQuery.sizeOf(context).width *
                                MediaQuery.devicePixelRatioOf(context))
                            .ceil(),
                        null,
                        NetworkImage(item.media.first.url ??
                            'https://via.placeholder.com/100'))
                    : const AssetImage('assets/img/food.png') as ImageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const Gap(10),
          // Food name
          Text(
            item.name ?? 'Unnamed Item',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.blackColor,
            ),
          ),
          const Gap(5),
          // Description
          Text(
            item.description ?? '',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.greyColor,
            ),
          ),
          const Gap(5),
          // Price
          Row(
            children: [
              CurrencyHelper.getCurrencySymbol(
                height: 12,
                width: 12,
                color: AppColors.blackColor,
              ),
              Text(
                '${item.price ?? 0}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
              ),
            ],
          ),
          const Gap(20),
          // Quantity and Favorite controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Quantity controls
              Row(
                children: [
                  Text(
                    'Quantity: ',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.blackColor,
                    ),
                  ),
                  Obx(() {
                    final quantity = controller.quantities[item.id] ?? 0;
                    return Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (quantity > 0) {
                              controller.updateQuantity(
                                item.id!,
                                false,
                                categoryId,
                              );
                            }
                          },
                          icon: Icon(
                            Icons.remove_circle_outline,
                            color: quantity > 0
                                ? AppColors.primary
                                : AppColors.greyColor,
                            size: 28,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primary),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$quantity',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blackColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            controller.updateQuantity(
                              item.id!,
                              true,
                              categoryId,
                            );
                          },
                          icon: Icon(
                            Icons.add_circle_outline,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              // Favorite button
              Obx(() {
                final isFavorite = controller.favorites[item.id] ?? false;
                return IconButton(
                  onPressed: () {
                    controller.toggleFavorite(item.id!);
                  },
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? AppColors.primaryColorLiteorange
                        : AppColors.greyColor,
                    size: 28,
                  ),
                );
              }),
            ],
          ),
          const Gap(20),
        ],
      ),
    );
  }
}
