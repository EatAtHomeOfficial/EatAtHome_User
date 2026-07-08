import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:logger/web.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/controllers/kitchenDetail_controller.dart';
import '../../../core/data/models/kitchen_detailBy_category.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/currency_helper.dart';
import '../../../core/utils/widgets/animation_helpers.dart';
import '../widget/foodDetail_modal.dart';
import '../widget/timmer_icon.dart';

class KitchenDetailScreen extends StatelessWidget {
  const KitchenDetailScreen({Key? key}) : super(key: key);

  void _showOutsideDeliveryRangePopup(BuildContext context) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color: AppColors.primaryColororange,
              ),
              const Gap(16),
              Text(
                'Outside Delivery Range'.tr,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(12),
              Text(
                'This kitchen is beyond 8 km from your selected address. Delivery is not available for this location.'
                    .tr,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.greyColor,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColororange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'OK'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // final KitchenController controller = Get.find<KitchenController>();
    final int kitchenId = Get.arguments['kitchen_id'] ?? 293;

    final controller = Get.put(
      KitchenController(),
      tag: 'kitchen_$kitchenId',
    );
    double width = MediaQuery.of(context).size.width;

    return Obx(() {
      // CHANGE: Use isKitchenLoading for initial loading state
      if (controller.isKitchenLoading.value) {
        return Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      // CHANGE: Only show full UI after kitchen details are loaded
      if (controller.kitchen.value == null) {
        return Scaffold(
          body: Center(child: Text('Failed to load kitchen details')),
        );
      }

      final kitchenData = controller.kitchen.value!.data!;
      Logger().i('Kitchen Data: ${kitchenData.preprationTime}');
      final media =
          kitchenData.media.isNotEmpty ? kitchenData.media.first : null;
      Logger().i('Kitchen isveg: ${kitchenData.isVeg}');

      // Show popup if outside delivery range (only once)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.shouldShowDeliveryRangePopup) {
          controller.markDeliveryRangePopupShown();
          _showOutsideDeliveryRangePopup(context);
        }
      });

      return Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: Obx(() {
          // Show bottom bar if there are items selected, adding to cart, or items already added
          final isItemsAdded = controller.showGoToCart.value;
          final shouldShow = controller.totalItems.value > 0 ||
              controller.isAddingToCart.value ||
              isItemsAdded;

          if (!shouldShow) {
            return const SizedBox.shrink();
          }

          // Get item count: use addedItemsCount if items are added, otherwise use selected items count
          int itemCount = isItemsAdded
              ? controller.addedItemsCount.value
              : controller.totalItems.value;

          return Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: AppColors.primaryColororange,
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$itemCount ${"item".tr}${itemCount == 1 ? '' : 's'} ${isItemsAdded ? "added".tr : "selected".tr}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // attempt to add items and navigate immediately on success
                    // final success =
                    await controller.addToCart();
                    // if (success) {
                    //   await navigateToCart();
                    // }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryColororange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: controller.isAddingToCart.value
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(
                                AppColors.primaryColororange),
                          ),
                        )
                      : Text(
                          "View Cart",
                          // isItemsAdded ? 'Go to Cart'.tr : 'Add to Cart'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
          );
        }),
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              // Top Image with Dynamic Title
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  kitchenName: kitchenData.name ?? '',
                  mediaUrl: media?.url,
                  kitchenId: kitchenId,
                  controller: controller,
                ),
              ),

              SliverToBoxAdapter(
                child: SlideInAnimation(
                  delay: const Duration(milliseconds: 200),
                  beginOffset: const Offset(0.0, 0.1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: width * 0.7,
                          child: Text(
                            kitchenData.name ?? '',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.blackColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryColororange,
                                AppColors.primaryColorLiteorange,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Row(
                            children: [
                              Text(
                                kitchenData.rate ?? '',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.background,
                                ),
                              ),
                              const Gap(0),
                              Icon(
                                Icons.star_border_outlined,
                                color: AppColors.background,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Description
              SliverToBoxAdapter(
                child: FadeInAnimation(
                  delay: const Duration(milliseconds: 250),
                  duration: const Duration(milliseconds: 500),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      kitchenData.description ?? '',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.blackColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
              // Preparation Time and Veg/Non-Veg Toggle

              SliverToBoxAdapter(
                child: FadeInAnimation(
                  delay: const Duration(milliseconds: 350),
                  child: Obx(() {
                    if (controller.coupons.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //  Padding(
                          //   padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          //   child: Text(
                          //     'Available Coupons',
                          //     style: TextStyle(
                          //       fontSize: 18,
                          //       fontWeight: FontWeight.w600,
                          //       color: AppColors.blackColor,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(
                            height: 50,
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.coupons.length,
                              separatorBuilder: (_, __) => const Gap(12),
                              itemBuilder: (context, i) {
                                final coupon = controller.coupons[i];

                                return Obx(() {
                                  final isApplied =
                                      controller.appliedCoupon.value?.id ==
                                          coupon.id;
                                  Logger().i(
                                      'Coupon ${coupon.code} isApplied: $isApplied');

                                  return Container(
                                    width: 160,
                                    padding: const EdgeInsets.all(08),
                                    decoration: BoxDecoration(
                                      color: AppColors.splashBackground,
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryColororange,
                                          AppColors.primaryColorLiteorange,
                                        ],
                                      ),
                                      border: Border.all(
                                        color: isApplied
                                            ? AppColors.green1
                                            : AppColors.greyColor,
                                        width: isApplied ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // ---- left icon ----
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.local_offer,
                                            color: AppColors.primaryColororange,
                                            size: 10,
                                          ),
                                        ),
                                        const Gap(10),

                                        // ---- coupon info ----
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                coupon.code ?? '',
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                  color: AppColors
                                                      .splashBackground,
                                                ),
                                              ),
                                              Text(
                                                '${coupon.discount}% off • Min ₹${coupon.minOrder}',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 10,
                                                    color: AppColors
                                                        .splashBackground,
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // InkWell(
                                        //   onTap: controller
                                        //               .isApplyingCoupon.value ||
                                        //           isApplied
                                        //       ? null
                                        //       : () => controller
                                        //           .applyCouponCode(coupon),
                                        //   child: Card(
                                        //     elevation: 10,
                                        //     child: Container(
                                        //       padding: EdgeInsets.symmetric(
                                        //           horizontal: 12, vertical: 6),
                                        //       decoration: BoxDecoration(
                                        //         color: isApplied
                                        //             ? AppColors.green1
                                        //             : AppColors
                                        //                 .splashBackground,
                                        //         borderRadius:
                                        //             BorderRadius.circular(6),
                                        //       ),
                                        //       child: Text(
                                        //         isApplied
                                        //             ? 'Applied'.tr
                                        //             : 'Apply'.tr,
                                        //         style: GoogleFonts.poppins(
                                        //           fontSize: 12,
                                        //           fontWeight: FontWeight.w600,
                                        //           color: isApplied
                                        //               ? AppColors
                                        //                   .splashBackground
                                        //               : AppColors
                                        //                   .primaryColororange,
                                        //         ),
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                  );
                                });
                              },
                            ),
                          ),
                          Gap(10)
                        ],
                      ),
                    );
                  }),
                ),
              ),

              SliverToBoxAdapter(
                child: SlideInAnimation(
                  delay: const Duration(milliseconds: 300),
                  beginOffset: const Offset(0.0, 0.1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // mainAxisAlignment: kitchenData.isVeg != '1'
                      //     ? MainAxisAlignment.spaceBetween
                      //     : MainAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Visibility(
                              visible: controller.order_preorder.value == 1,
                              child: HalfColoredIcon(
                                icon: Icons.timer,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                            Visibility(
                                visible: controller.order_preorder.value == 1,
                                child: const Gap(5)),
                            Visibility(
                              visible: controller.order_preorder.value == 1,
                              child: Text(
                                kitchenData.preprationTime ?? '',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.blackColor,
                                ),
                              ),
                            ),
                            Gap(5),
                            Image.asset(
                              kitchenData.isVeg == '1'
                                  ? "assets/img/veg_icon.png"
                                  : "assets/img/non_veg_icon.png",
                              height: 20,
                              width: 25,
                            ),
                          ],
                        ),
                        Obx(() {
                          final timing = controller.getCurriesAndSidesTiming();

                          return InkWell(
                            onTap: () {
                              if (controller.isCurriesAndSidesSelected.value) {
                                // Deselect if already selected
                                controller.deselectCurriesAndSides();
                              } else {
                                // Select Curries & Sides
                                controller.selectCurriesAndSides();
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 25, vertical: 5),
                              decoration: BoxDecoration(
                                color:
                                    controller.isCurriesAndSidesSelected.value
                                        ? AppColors.green1
                                        : AppColors.primaryColororange,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    controller.isCurriesAndSidesSelected.value
                                        ? Border.all(
                                            color: AppColors.green1,
                                            width: 2,
                                          )
                                        : null,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Curries & Sides',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    timing,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        })
                        // Commented out veg mode toggle as per design requirement
                        // Visibility(
                        //   visible: kitchenData.isVeg != '1',
                        //   child: Row(
                        //     children: [
                        //       Text(
                        //         "veg_mode".tr,
                        //         style: GoogleFonts.poppins(
                        //           fontSize: 14,
                        //           color: AppColors.blackColor,
                        //           fontWeight: FontWeight.w600,
                        //         ),
                        //       ),
                        //       const Gap(5),
                        //       Obx(() => FlutterSwitch(
                        //             width: 60,
                        //             height: 25,
                        //             showOnOff: true,
                        //             activeTextColor: Colors.white,
                        //             inactiveTextColor: Colors.white,
                        //             activeColor: AppColors.green1,
                        //             inactiveColor: AppColors.text_color3,
                        //             value: controller.isVeg.value,
                        //             activeText: 'VEG'.tr,
                        //             inactiveText: 'VEG'.tr,
                        //             valueFontSize: 12.0,
                        //             activeTextFontWeight: FontWeight.w400,
                        //             inactiveTextFontWeight: FontWeight.w400,
                        //             toggleSize: 15,
                        //             activeToggleColor: Colors.white,
                        //             inactiveToggleColor: Colors.white,
                        //             onToggle: (val) {
                        //               controller.toggleVegNonVeg(val);
                        //             },
                        //           )),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ),

              // Today/Tomorrow Selection - Show when in preorder mode (3+ Hrs tab)
              SliverToBoxAdapter(
                child: Obx(() {
                  final homeController = Get.find<HomeController>();
                  final day = ["Today".tr, "Tomorrow".tr];
                  return Visibility(
                    visible: homeController.currentTabIndex.value == 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: day.map((d) {
                          return InkWell(
                            onTap: () {
                              homeController.changeDay(d);
                              // Reload kitchen details when day changes
                              final int kitchenId =
                                  Get.arguments['kitchen_id'] ?? 293;
                              controller.fetchKitchenDetails(kitchenId);
                              Logger().i('Selected day: $d');
                            },
                            child: Container(
                              width: (width - 60) / day.length,
                              decoration: BoxDecoration(
                                color: homeController.selectedDay.value == d
                                    ? AppColors.primary
                                    : AppColors.splashBackground,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: homeController.selectedDay.value != d
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(8, 8),
                                        ),
                                      ]
                                    : [],
                              ),
                              height: 40,
                              child: Center(
                                child: Text(
                                  d.tr,
                                  style: GoogleFonts.poppins(
                                    color: homeController.selectedDay.value == d
                                        ? Colors.white
                                        : AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }),
              ),
              // Pinned Tabs
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarHeaderDelegate(
                  Obx(() {
                    // Observe tabDataList to trigger rebuild when it changes
                    final tabs = controller.tabDataList;
                    // final isCurriesSelected =
                    //     controller.isCurriesAndSidesSelected.value;

                    if (controller.tabController == null || tabs.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return TabBar(
                      indicatorSize: TabBarIndicatorSize.tab,
                      controller: controller.tabController!,
                      isScrollable: false,
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      indicator: BoxDecoration(
                        color: AppColors.primaryColororange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      labelColor: Colors.white,
                      // indicatorPadding: EdgeInsetsGeometry.symmetric(horizontal: 0),
                      unselectedLabelColor:
                          //  isCurriesSelected
                          //     ? AppColors.greyColor
                          //     :
                          AppColors.blackColor,
                      unselectedLabelStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      labelPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      dividerColor: Colors.transparent,

                      tabs: tabs.map((tab) {
                        return Tab(
                          child: Opacity(
                            // Make tabs semi-transparent when Curries & Sides is selected
                            opacity:
                                //  isCurriesSelected ? 0.5 :
                                1.0,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0, vertical: 4.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      tab['name']!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        height: 1.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Gap(2),
                                  Flexible(
                                    child: Text(
                                      tab['timing']!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w400,
                                        height: 1.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }),
                ),
              ),
              // Veg/Non-Veg Tab Section (Full Width)
              SliverPersistentHeader(
                pinned: false,
                delegate: _VegNonVegTabDelegate(
                  controller: controller,
                  kitchenData: kitchenData,
                ),
              ),
              Obx(() {
                if (controller.tabDataList.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final activeCategoryId = controller
                        .isCurriesAndSidesSelected.value
                    ? controller.curriesAndSidesCategoryId
                    : (controller.activeCategoryId.value.isNotEmpty
                        ? controller.activeCategoryId.value
                        : controller
                                .tabDataList[controller.selectedTabIndex.value]
                            ['categoryId']!);
                final items = controller.isCurriesAndSidesSelected.value
                    ? (controller.foodsByCategory[
                            controller.curriesAndSidesCategoryId] ??
                        [])
                    : controller.getFilteredItems(
                        controller.selectedTabIndex.value,
                      );
                final isLoading =
                    controller.isLoading[activeCategoryId] ?? false;

                if (isLoading && items.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 10.0,
                    ),
                    sliver: buildFoodGridShimmer(),
                  );
                }

                if (items.isEmpty) {
                  return SliverToBoxAdapter(
                    child: buildEmptyState(),
                  );
                }

                return buildFoodGrid(
                  items,
                  controller,
                );
              }),
              Obx(() {
                final curriesItems = controller.foodsByCategory[
                        controller.curriesAndSidesCategoryId] ??
                    [];

                if (controller.isCurriesAndSidesSelected.value ||
                    curriesItems.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }

                return SliverToBoxAdapter(child: buildCurriesDivider());
              }),
              Obx(() {
                final curriesItems = controller.foodsByCategory[
                        controller.curriesAndSidesCategoryId] ??
                    [];
                final isLoading = controller
                        .isLoading[controller.curriesAndSidesCategoryId] ??
                    false;

                if (controller.isCurriesAndSidesSelected.value ||
                    (curriesItems.isEmpty && !isLoading)) {
                  return const SliverPadding(
                    padding: EdgeInsets.zero,
                    sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
                  );
                }

                if (isLoading && curriesItems.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 10.0,
                    ),
                    sliver: buildFoodGridShimmer(),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0.0,
                    vertical: 10.0,
                  ),
                  sliver: buildFoodGrid(curriesItems, controller),
                );
              }),
              // Food Items with Shimmer
              // SliverPadding(
              //   padding: const EdgeInsets.symmetric(
              //       horizontal: 20.0, vertical: 10.0),
              //   sliver: Obx(() {
              //     if (controller.tabDataList.isEmpty) {
              //       return SliverFillRemaining(
              //         child: Center(
              //           child: CircularProgressIndicator(),
              //         ),
              //       );
              //     }
              //     // Get category ID - use '12' if Curries & Sides is selected
              //     final categoryId = controller.isCurriesAndSidesSelected.value
              //         ? controller.curriesAndSidesCategoryId
              //         : controller
              //                 .tabDataList[controller.selectedTabIndex.value]
              //             ['categoryId']!;

              //     // final filteredItems = controller
              //     //     .getFilteredItems(controller.selectedTabIndex.value);
              //     final normalItems = controller.getFilteredItems(
              //       controller.selectedTabIndex.value,
              //     );

              //     final curriesItems = controller.foodsByCategory[
              //             controller.curriesAndSidesCategoryId] ??
              //         [];

              //     final showCurriesSection =
              //         !controller.isCurriesAndSidesSelected.value &&
              //             curriesItems.isNotEmpty;
              //     final isCategoryLoading =
              //         controller.isLoading[categoryId] ?? false;

              //     if (isCategoryLoading && normalItems.isEmpty) {
              //       return SliverList(
              //         delegate: SliverChildBuilderDelegate(
              //           (context, index) => const ShimmerPlaceholder(),
              //           childCount: 5, // Show 5 shimmer placeholders
              //         ),
              //       );
              //     }

              //     // Show empty state when no food items are available
              //     if (!isCategoryLoading && normalItems.isEmpty) {
              //       return SliverFillRemaining(
              //         hasScrollBody: false,
              //         child: Center(
              //           child: Column(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: [
              //               Image.asset(
              //                 'assets/img/no_food_available.png',
              //                 width: 180,
              //                 height: 180,
              //                 fit: BoxFit.contain,
              //               ),
              //               const Gap(20),
              //               Text(
              //                 'No food available'.tr,
              //                 style: GoogleFonts.poppins(
              //                   fontSize: 18,
              //                   fontWeight: FontWeight.w600,
              //                   color: AppColors.blackColor,
              //                 ),
              //               ),
              //               const Gap(8),
              //               Text(
              //                 'Check back later for new items'.tr,
              //                 style: GoogleFonts.poppins(
              //                   fontSize: 14,
              //                   fontWeight: FontWeight.w400,
              //                   color: AppColors.greyColor,
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       );
              //     }

              //     return SliverList(
              //       delegate: SliverChildListDelegate(
              //         [
              //           // buildFoodGrid(normalItems, controller),
              //           // if (showCurriesSection) buildCurriesDivider(),
              //           // if (showCurriesSection)
              //           //   buildFoodGrid(curriesItems, controller),

              //           SliverPadding(
              //             padding: EdgeInsets.symmetric(
              //               horizontal: 20,
              //               vertical: 10,
              //             ),
              //             sliver: buildFoodGrid(
              //               normalItems,
              //               controller,
              //             ),
              //           ),
              //           if (showCurriesSection)
              //             SliverToBoxAdapter(
              //               child: buildCurriesDivider(),
              //             ),
              //           if (showCurriesSection)
              //             SliverPadding(
              //               padding: EdgeInsets.symmetric(
              //                 horizontal: 20,
              //                 vertical: 10,
              //               ),
              //               sliver: buildFoodGrid(
              //                 curriesItems,
              //                 controller,
              //               ),
              //             ),
              //         ],
              //       ),
              //     );

              //     // return SliverGrid(
              //     //   gridDelegate:
              //     //       const SliverGridDelegateWithMaxCrossAxisExtent(
              //     //     maxCrossAxisExtent: 200,
              //     //     crossAxisSpacing: 10,
              //     //     mainAxisSpacing: 10,
              //     //     mainAxisExtent: 240,
              //     //     // childAspectRatio: 0.7,
              //     //   ),
              //     //   delegate: SliverChildBuilderDelegate(
              //     //     (context, index) {
              //     //       final item = filteredItems[index];
              //     //       return StaggeredAnimation(
              //     //         index: index,
              //     //         baseDuration: const Duration(milliseconds: 400),
              //     //         staggerDelay: const Duration(milliseconds: 50),
              //     //         child: HoverAnimation(
              //     //           scaleAmount: 0.98,
              //     //           onTap: () {
              //     //             // Use category 12 if Curries & Sides is selected, otherwise use selected tab's category
              //     //             final categoryId =
              //     //                 controller.isCurriesAndSidesSelected.value
              //     //                     ? controller.curriesAndSidesCategoryId
              //     //                     : controller.tabDataList[controller
              //     //                         .selectedTabIndex
              //     //                         .value]['categoryId']!;
              //     //             showModalBottomSheet(
              //     //               context: context,
              //     //               shape: RoundedRectangleBorder(
              //     //                 borderRadius: BorderRadius.vertical(
              //     //                     top: Radius.circular(20)),
              //     //               ),
              //     //               builder: (context) => BottomSheetContent(
              //     //                 item: item,
              //     //                 controller: controller,
              //     //                 categoryId: categoryId,
              //     //               ),
              //     //             );
              //     //           },
              //     //           child: Card(
              //     //             elevation: 2,
              //     //             shape: RoundedRectangleBorder(
              //     //               borderRadius: BorderRadius.circular(12),
              //     //             ),
              //     //             child: Column(
              //     //               mainAxisSize: MainAxisSize.min,
              //     //               children: [
              //     //                 Container(
              //     //                   width: double.infinity,
              //     //                   height: 108,
              //     //                   decoration: BoxDecoration(
              //     //                     borderRadius: BorderRadius.circular(10),
              //     //                     image: DecorationImage(
              //     //                       image: item.media.isNotEmpty
              //     //                           ? NetworkImage(item
              //     //                                   .media.first.url ??
              //     //                               'https://via.placeholder.com/100')
              //     //                           : const AssetImage(
              //     //                                   'assets/img/food.png')
              //     //                               as ImageProvider,
              //     //                       fit: BoxFit.fill,
              //     //                     ),
              //     //                   ),
              //     //                   child: Align(
              //     //                     alignment: Alignment.topRight,
              //     //                     child: Obx(() => IconButton(
              //     //                           onPressed: () {
              //     //                             controller
              //     //                                 .toggleFavorite(item.id!);
              //     //                           },
              //     //                           icon: Icon(
              //     //                             controller.favorites[item.id] ??
              //     //                                     false
              //     //                                 ? Icons.favorite
              //     //                                 : Icons.favorite_border,
              //     //                             color: AppColors.primary,
              //     //                             size: 24,
              //     //                           ),
              //     //                         )),
              //     //                   ),
              //     //                 ),
              //     //                 Padding(
              //     //                   padding: const EdgeInsets.symmetric(
              //     //                       horizontal: 10, vertical: 8),
              //     //                   child: Column(
              //     //                     crossAxisAlignment:
              //     //                         CrossAxisAlignment.start,
              //     //                     mainAxisSize: MainAxisSize.min,
              //     //                     children: [
              //     //                       // Veg/Non-Veg Icon
              //     //                       Image.asset(
              //     //                         item.isVeg == '1'
              //     //                             ? 'assets/img/veg_icon.png'
              //     //                             : 'assets/img/non_veg_icon.png',
              //     //                         height: 18,
              //     //                         width: 18,
              //     //                       ),
              //     //                       // const Gap(5),
              //     //                       // Food Name
              //     //                       SizedBox(
              //     //                         width: 200,
              //     //                         child: Text(
              //     //                           item.name ?? 'Unnamed Item',
              //     //                           style: GoogleFonts.poppins(
              //     //                             fontSize: 14,
              //     //                             fontWeight: FontWeight.bold,
              //     //                             color: AppColors.blackColor,
              //     //                           ),
              //     //                           maxLines: 1,
              //     //                           overflow: TextOverflow.ellipsis,
              //     //                         ),
              //     //                       ),
              //     //                       // Extras (e.g., package items count or standards)
              //     //                       SizedBox(
              //     //                         width: 200,
              //     //                         child: Text(
              //     //                           item.description ?? "",
              //     //                           style: GoogleFonts.poppins(
              //     //                             fontSize: 12,
              //     //                             color: AppColors.greyColor,
              //     //                           ),
              //     //                           maxLines: 1,
              //     //                           overflow: TextOverflow.ellipsis,
              //     //                         ),
              //     //                       ),
              //     //                       // const Gap(5),
              //     //                       // Price
              //     //                       Row(
              //     //                         mainAxisSize: MainAxisSize.min,
              //     //                         children: [
              //     //                           Row(
              //     //                             mainAxisSize: MainAxisSize.min,
              //     //                             children: [
              //     //                               CurrencyHelper
              //     //                                   .getCurrencySymbol(
              //     //                                 height: 10,
              //     //                                 width: 10,
              //     //                                 color: AppColors.blackColor,
              //     //                               ),
              //     //                               Text(
              //     //                                 '${double.parse(item.price!).round()}',
              //     //                                 style: GoogleFonts.poppins(
              //     //                                   fontSize: 14,
              //     //                                   fontWeight: FontWeight.w600,
              //     //                                   color: AppColors.blackColor,
              //     //                                 ),
              //     //                               ),
              //     //                             ],
              //     //                           ),
              //     //                           Row(
              //     //                             mainAxisAlignment:
              //     //                                 MainAxisAlignment.start,
              //     //                             children: [
              //     //                               Obx(() => IconButton(
              //     //                                     onPressed: controller
              //     //                                             .isOutsideDeliveryRange
              //     //                                             .value
              //     //                                         ? null
              //     //                                         : () {
              //     //                                             // Use category 12 if Curries & Sides is selected
              //     //                                             final categoryId = controller
              //     //                                                     .isCurriesAndSidesSelected
              //     //                                                     .value
              //     //                                                 ? controller
              //     //                                                     .curriesAndSidesCategoryId
              //     //                                                 : controller
              //     //                                                         .tabDataList[
              //     //                                                     controller
              //     //                                                         .selectedTabIndex
              //     //                                                         .value]['categoryId']!;
              //     //                                             controller
              //     //                                                 .updateQuantity(
              //     //                                               item.id!,
              //     //                                               false,
              //     //                                               categoryId,
              //     //                                             );
              //     //                                           },
              //     //                                     icon: Icon(
              //     //                                       Icons
              //     //                                           .remove_circle_outline,
              //     //                                       color: controller
              //     //                                               .isOutsideDeliveryRange
              //     //                                               .value
              //     //                                           ? AppColors
              //     //                                               .greyColor
              //     //                                           : AppColors.primary,
              //     //                                       size: 20,
              //     //                                     ),
              //     //                                   )),
              //     //                               Obx(() => Text(
              //     //                                     '${controller.quantities[item.id] ?? 0}',
              //     //                                     style:
              //     //                                         GoogleFonts.poppins(
              //     //                                       fontSize: 14,
              //     //                                       fontWeight:
              //     //                                           FontWeight.w600,
              //     //                                       color: AppColors
              //     //                                           .blackColor,
              //     //                                     ),
              //     //                                   )),
              //     //                               Obx(() => IconButton(
              //     //                                     onPressed: controller
              //     //                                             .isOutsideDeliveryRange
              //     //                                             .value
              //     //                                         ? null
              //     //                                         : () {
              //     //                                             // Use category 12 if Curries & Sides is selected
              //     //                                             final categoryId = controller
              //     //                                                     .isCurriesAndSidesSelected
              //     //                                                     .value
              //     //                                                 ? controller
              //     //                                                     .curriesAndSidesCategoryId
              //     //                                                 : controller
              //     //                                                         .tabDataList[
              //     //                                                     controller
              //     //                                                         .selectedTabIndex
              //     //                                                         .value]['categoryId']!;
              //     //                                             controller
              //     //                                                 .updateQuantity(
              //     //                                               item.id!,
              //     //                                               true,
              //     //                                               categoryId,
              //     //                                             );
              //     //                                           },
              //     //                                     icon: Icon(
              //     //                                       Icons
              //     //                                           .add_circle_outline,
              //     //                                       color: controller
              //     //                                               .isOutsideDeliveryRange
              //     //                                               .value
              //     //                                           ? AppColors
              //     //                                               .greyColor
              //     //                                           : AppColors.primary,
              //     //                                       size: 20,
              //     //                                     ),
              //     //                                   )),
              //     //                             ],
              //     //                           ),
              //     //                         ],
              //     //                       ),
              //     //                     ],
              //     //                   ),
              //     //                 ),
              //     //               ],
              //     //             ),
              //     //           ),
              //     //           // child: CustomVerticalContainer(
              //     //           //   item: item,
              //     //           //   kitchenId: kitchenId,
              //     //           // )
              //     //         ),
              //     //       );
              //     //     },
              //     //     childCount: filteredItems.length,
              //     //   ),
              //     // );
              //   }),
              // ),
            ],
          ),
        ),
      );
    });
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
                              ? NetworkImage(item.media.first.url ??
                                  'https://via.placeholder.com/100')
                              : const AssetImage('assets/img/food.png')
                                  as ImageProvider,
                          fit: BoxFit.fill,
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Obx(() => IconButton(
                                        onPressed: controller
                                                .isOutsideDeliveryRange.value
                                            ? null
                                            : () {
                                                // Use category 12 if Curries & Sides is selected
                                                final categoryId = controller
                                                        .isCurriesAndSidesSelected
                                                        .value
                                                    ? controller
                                                        .curriesAndSidesCategoryId
                                                    : controller.tabDataList[
                                                            controller
                                                                .selectedTabIndex
                                                                .value]
                                                        ['categoryId']!;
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
                                        onPressed: controller
                                                .isOutsideDeliveryRange.value
                                            ? null
                                            : () {
                                                // Use category 12 if Curries & Sides is selected
                                                final categoryId = controller
                                                        .isCurriesAndSidesSelected
                                                        .value
                                                    ? controller
                                                        .curriesAndSidesCategoryId
                                                    : controller.tabDataList[
                                                            controller
                                                                .selectedTabIndex
                                                                .value]
                                                        ['categoryId']!;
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
                                      )),
                                ],
                              ),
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final String kitchenName;
  final String? mediaUrl;
  final int kitchenId;
  final KitchenController controller;

  _SliverAppBarDelegate({
    required this.kitchenName,
    required this.mediaUrl,
    required this.kitchenId,
    required this.controller,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double progress = shrinkOffset / maxExtent;
    final double titleOpacity = progress > 0.7 ? (progress - 0.7) / 0.3 : 0.0;
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.splashBackground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          if (mediaUrl != null)
            Hero(
              tag: 'kitchen_image_$kitchenId',
              // child: FadeInAnimation(
              // duration: const Duration(milliseconds: 600),
              // curve: Curves.easeOutCubic,
              child: CachedNetworkImage(
                imageUrl: mediaUrl!,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Icon(
                  Icons.broken_image,
                  size: 50,
                  color: AppColors.greyColor,
                ),
              ),
              // ),
            ),
          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Title (visible only when collapsed)
          Positioned(
            top: statusBarHeight, // Offset by status bar height
            left: 60,
            right: 60,
            child: Opacity(
              opacity: titleOpacity.clamp(0.0, 1.0),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Text(
                    kitchenName,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
          // Leading (Back Button)
          Positioned(
            top: statusBarHeight, // Offset by status bar height
            left: 0,
            child: IconButton(
              icon: CircleAvatar(
                backgroundColor: Colors.grey.withOpacity(0.5),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              onPressed: () {
                Get.back();
              },
            ),
          ),
          // Actions (Favorites Icon)
          Positioned(
            top: statusBarHeight, // Offset by status bar height
            right: 0,
            child: Obx(() => IconButton(
                  icon: CircleAvatar(
                    backgroundColor: Colors.grey.withOpacity(0.5),
                    child: Icon(
                      controller.isKitchenFavorite.value
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: controller.isKitchenFavorite.value
                          ? AppColors.primaryColorLiteorange
                          : Colors.white,
                      size: 30,
                    ),
                  ),
                  onPressed: () {
                    controller.favoriteKitchen(kitchenId);
                  },
                )),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 200.0;

  @override
  double get minExtent =>
      56.0 +
      MediaQueryData.fromView(WidgetsBinding.instance.window).padding.top;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget tabBar;

  _TabBarHeaderDelegate(this.tabBar);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(
      height: maxExtent,
      child: Container(
        color: AppColors.splashBackground,
        child: tabBar,
      ),
    );
  }

  @override
  double get maxExtent => 65.0;

  @override
  double get minExtent => 65.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _VegNonVegTabDelegate extends SliverPersistentHeaderDelegate {
  final KitchenController controller;
  final dynamic kitchenData;

  _VegNonVegTabDelegate({
    required this.controller,
    required this.kitchenData,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    Logger().i('isVeg =====>: ${controller.isVeg.value}');
    // Only show if kitchen is not pure veg
    if (kitchenData.isVeg == '1') {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.splashBackground,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => GestureDetector(
                  onTap: () {
                    if (!controller.isVeg.value) {
                      controller.toggleVegNonVeg(true);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: controller.isVeg.value
                          ? AppColors.green1
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: controller.isVeg.value
                            ? AppColors.green1
                            : AppColors.greyColor,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/img/veg_icon.png",
                          height: 20,
                          width: 25,
                        ),
                        const Gap(8),
                        Text(
                          'VEG'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: controller.isVeg.value
                                ? Colors.white
                                : AppColors.blackColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ),
          const Gap(12),
          Expanded(
            child: Obx(() => GestureDetector(
                  onTap: () {
                    if (controller.isVeg.value) {
                      controller.toggleVegNonVeg(false);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: !controller.isVeg.value
                          ? AppColors.primaryColororange
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: !controller.isVeg.value
                            ? AppColors.primaryColororange
                            : AppColors.greyColor,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/img/non_veg_icon.png",
                          height: 20,
                          width: 25,
                        ),
                        const Gap(8),
                        Text(
                          'NON-VEG'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: !controller.isVeg.value
                                ? Colors.white
                                : AppColors.blackColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => kitchenData.isVeg == '1' ? 0.0 : 70.0;

  @override
  double get minExtent => kitchenData.isVeg == '1' ? 0.0 : 70.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
