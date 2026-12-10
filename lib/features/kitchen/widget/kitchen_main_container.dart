import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/controllers/kitchenDetail_controller.dart';
import '../../../../core/data/models/kitchen_detail_model.dart';
// import '../../../core/data/models/kitchen_detailBy_category.dart';
import '../../../core/data/models/kitchen_detailBy_category.dart' show The9;
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/widgets/animation_helpers.dart';
import 'foodDetail_modal.dart';
import 'kitchen_delivery_section.dart';
import 'kitchen_food_section.dart';
import 'kitchen_info_section.dart';
import 'kitchen_meal_tabs.dart';

class KitchenMainContainer extends StatelessWidget {
  final KitchenController controller;
  final Data kitchen;
  final int kitchenId;
  final Future<String>? kitchenDistanceFuture;

  const KitchenMainContainer({
    key,
    required this.controller,
    required this.kitchen,
    required this.kitchenId,
    this.kitchenDistanceFuture,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
        child: ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(30),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(30),
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            //--------------------------------------
            // Kitchen Info
            //--------------------------------------

            SliverToBoxAdapter(
              child: KitchenInfoSection(
                controller: controller,
                kitchen: kitchen,
              ),
            ),
            //--------------------------------------
            // Delivery
            //--------------------------------------

            SliverToBoxAdapter(
              child: KitchenDeliverySection(
                controller: controller,
                kitchen: kitchen,
                kitchenDistanceFuture: kitchenDistanceFuture,
              ),
            ),

            //--------------------------------------
            // Meal Tabs
            //--------------------------------------

            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedHeaderDelegate(
                child: KitchenMealTabs(
                  controller: controller,
                ),
                height: 72,
              ),
            ),

            //--------------------------------------
            // Food List (KitchenFoodSection returns slivers)
            //--------------------------------------

            SliverPadding(
              padding: const EdgeInsets.only(bottom: 110),
              sliver: KitchenFoodSection(
                controller: controller,
                buildFoodGrid: buildFoodGrid,
                buildFoodGridShimmer: buildFoodGridShimmer,
                buildCurriesDivider: buildCurriesDivider,
                buildEmptyState: buildEmptyState,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget buildCurriesDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 20,
      ),
      child: Row(
        children: [
          Expanded(
            child: Divider(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Text(
              "Curries & Sides",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Divider(),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Image.asset(
            'assets/img/no_food_available.png',
            width: 180,
            height: 180,
            fit: BoxFit.contain,
          ),
          const Gap(16),
          Text(
            'No food available'.tr,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.blackColor,
            ),
          ),
          const Gap(8),
          Text(
            'Check back later for new items'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.greyColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget buildFoodGridShimmer() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 240,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 108,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Gap(8),
                      Container(
                        height: 14,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Gap(6),
                      Container(
                        height: 12,
                        width: 120,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Gap(12),
                      Row(
                        children: [
                          Container(
                            height: 12,
                            width: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            height: 24,
                            width: 24,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        childCount: 4,
      ),
    );
  }

  SliverGrid buildFoodGrid(List<The9> items, KitchenController controller) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 240,
        // childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          return StaggeredAnimation(
            index: index,
            baseDuration: const Duration(milliseconds: 400),
            staggerDelay: const Duration(milliseconds: 50),
            child: HoverAnimation(
              scaleAmount: 0.98,
              onTap: () {
                // Use category 12 if Curries & Sides is selected, otherwise use selected tab's category
                final categoryId = controller.isCurriesAndSidesSelected.value
                    ? controller.curriesAndSidesCategoryId
                    : controller.tabDataList[controller.selectedTabIndex.value]
                        ['categoryId']!;
                showModalBottomSheet(
                  context: context,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) => BottomSheetContent(
                    item: item,
                    controller: controller,
                    categoryId: categoryId,
                  ),
                );
              },
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: DecorationImage(
                          image: item.media.isNotEmpty
                              ? ResizeImage.resizeIfNeeded(
                                  (200 * MediaQuery.devicePixelRatioOf(context))
                                      .ceil(),
                                  null,
                                  NetworkImage(item.media.first.url ??
                                      'https://via.placeholder.com/100'))
                              : const AssetImage('assets/img/food.png')
                                  as ImageProvider,
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Obx(() => IconButton(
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
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Veg/Non-Veg Icon
                          Image.asset(
                            item.isVeg == '1'
                                ? 'assets/img/veg_icon.png'
                                : 'assets/img/non_veg_icon.png',
                            height: 18,
                            width: 18,
                          ),
                          // const Gap(5),
                          // Food Name
                          SizedBox(
                            width: 200,
                            child: Text(
                              item.name ?? 'Unnamed Item',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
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
                                color: AppColors.blackColor.withOpacity(0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // const Gap(5),
                          // Price
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CurrencyHelper.getCurrencySymbol(
                                    height: 10,
                                    width: 10,
                                    color: AppColors.blackColor,
                                  ),
                                  Text(
                                    '${double.parse(item.price!).round()}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.blackColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Obx(() {
                                final quantity =
                                    controller.quantities[item.id] ?? 0;
                                final categoryId =
                                    controller.isCurriesAndSidesSelected.value
                                        ? controller.curriesAndSidesCategoryId
                                        : controller.tabDataList[controller
                                            .selectedTabIndex
                                            .value]['categoryId']!;

                                if (quantity == 0) {
                                  return ElevatedButton(
                                    onPressed:
                                        controller.isOutsideDeliveryRange.value
                                            ? null
                                            : () {
                                                controller.updateQuantity(
                                                  item.id!,
                                                  true,
                                                  categoryId,
                                                );
                                              },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'Add'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }

                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    IconButton(
                                      onPressed: controller
                                              .isOutsideDeliveryRange.value
                                          ? null
                                          : () {
                                              controller.updateQuantity(
                                                item.id!,
                                                false,
                                                categoryId,
                                              );
                                            },
                                      icon: Icon(
                                        Icons.remove_circle_outline,
                                        color: controller
                                                .isOutsideDeliveryRange.value
                                            ? AppColors.greyColor
                                            : AppColors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    Text(
                                      '$quantity',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.blackColor,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: controller
                                              .isOutsideDeliveryRange.value
                                          ? null
                                          : () {
                                              controller.updateQuantity(
                                                item.id!,
                                                true,
                                                categoryId,
                                              );
                                            },
                                      icon: Icon(
                                        Icons.add_circle_outline,
                                        color: controller
                                                .isOutsideDeliveryRange.value
                                            ? AppColors.greyColor
                                            : AppColors.primary,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // child: CustomVerticalContainer(
              //   item: item,
              //   kitchenId: kitchenId,
              // )
            ),
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  final double height;

  _PinnedHeaderDelegate({
    required this.child,
    required this.height,
  });

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: child,
    );
  }

  @override
  bool shouldRebuild(_) => false;
}
