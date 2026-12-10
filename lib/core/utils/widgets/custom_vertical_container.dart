import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../controllers/kitchenDetail_controller.dart';
import '../../data/models/kitchen_detailBy_category.dart';
import '../constants/app_color_constants.dart';
import '../../utils/currency_helper.dart';

class CustomVerticalContainer extends StatelessWidget {
  final The9 item;
  final int? kitchenId;

  const CustomVerticalContainer({
    Key? key,
    required this.item,
    this.kitchenId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // CHANGE: Use Get.find with tag to access controller
    final int resolvedKitchenId =
        kitchenId ?? Get.arguments?['kitchen_id'] ?? 293;
    final controller =
        Get.find<KitchenController>(tag: 'kitchen_$resolvedKitchenId');
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Image
          Container(
            width: 100,
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: item.media.isNotEmpty
                    ? ResizeImage.resizeIfNeeded(
                        (100 * MediaQuery.devicePixelRatioOf(context)).ceil(),
                        null,
                        NetworkImage(item.media.first.url ??
                            'https://via.placeholder.com/100'))
                    : const AssetImage('assets/img/food.png') as ImageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const Gap(10),
          // Right: Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Veg/Non-Veg Icon
                Image.asset(
                  item.isVeg == '1'
                      ? 'assets/img/veg_icon.png'
                      : 'assets/img/non_veg_icon.png',
                  height: 20,
                  width: 25,
                ),
                const Gap(5),
                // Food Name
                SizedBox(
                  width: 200,
                  child: Text(
                    item.name ?? 'Unnamed Item',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blackColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Extras (e.g., package items count or standards)
                SizedBox(
                  width: 200,
                  child: Text(
                    item.description ?? "",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.greyColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Gap(5),
                // Price
                Row(
                  children: [
                    CurrencyHelper.getCurrencySymbol(
                      height: 10,
                      width: 10,
                      color: AppColors.blackColor,
                    ),
                    Text(
                      '${item.price ?? 0}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ],
                ),
                const Gap(5),
                // Quantity and Favorite Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Obx(() => IconButton(
                              onPressed: controller.isOutsideDeliveryRange.value
                                  ? null
                                  : () {
                                      // Use category 12 if Curries & Sides is selected
                                      final categoryId = controller
                                              .isCurriesAndSidesSelected.value
                                          ? controller.curriesAndSidesCategoryId
                                          : controller.tabDataList[controller
                                              .selectedTabIndex
                                              .value]['categoryId']!;
                                      controller.updateQuantity(
                                        item.id!,
                                        false,
                                        categoryId,
                                      );
                                    },
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: controller.isOutsideDeliveryRange.value
                                    ? AppColors.greyColor
                                    : AppColors.primary,
                                size: 24,
                              ),
                            )),
                        Obx(() => Text(
                              '${controller.quantities[item.id] ?? 0}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blackColor,
                              ),
                            )),
                        Obx(() => IconButton(
                              onPressed: controller.isOutsideDeliveryRange.value
                                  ? null
                                  : () {
                                      // Use category 12 if Curries & Sides is selected
                                      final categoryId = controller
                                              .isCurriesAndSidesSelected.value
                                          ? controller.curriesAndSidesCategoryId
                                          : controller.tabDataList[controller
                                              .selectedTabIndex
                                              .value]['categoryId']!;
                                      controller.updateQuantity(
                                        item.id!,
                                        true,
                                        categoryId,
                                      );
                                    },
                              icon: Icon(
                                Icons.add_circle_outline,
                                color: controller.isOutsideDeliveryRange.value
                                    ? AppColors.greyColor
                                    : AppColors.primary,
                                size: 24,
                              ),
                            )),
                      ],
                    ),
                    Obx(() => IconButton(
                          onPressed: () {
                            controller.toggleFavorite(item.id!);
                          },
                          icon: Icon(
                            controller.favorites[item.id] ?? false
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
