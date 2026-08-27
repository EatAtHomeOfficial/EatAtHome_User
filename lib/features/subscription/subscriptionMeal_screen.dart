import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:intl/intl.dart';

import '../../core/controllers/home_controller.dart';
import '../../core/controllers/subscription_controller.dart';
import '../../core/data/models/subscriptionDetail_model.dart';
import '../../core/data/services/location_service.dart';
import '../../core/data/services/storage_service.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/constants/app_color_constants.dart';
import '../../core/utils/currency_helper.dart';
import '../../core/utils/widgets/locationList_modal.dart';
import '../../features/auth/views/login_screen.dart';
import 'widgets/featured_icons.dart';

class SubscriptionMealScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    return Scaffold(
        backgroundColor: const Color(0xffFAF6EF),
        body: SafeArea(
          child: Obx(() {
            if (ctrl.isLoadingMeals.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return CustomScrollView(slivers: [
              _subscriptionHeader(context),
              _mealTabs(),
              SliverToBoxAdapter(
                child: GetBuilder<SubscriptionController>(
                  init: ctrl,
                  builder: (_) {
                    switch (ctrl.tabController.index) {
                      case 0:
                        return _subscriptionMealCard(
                          title: "Breakfast".tr,
                          subtitle: "Nutritious start to your day!",
                          price: ctrl.breakfastPrice,
                          nonVegPrice: ctrl.breakfastPriceNonVeg,
                          menuList: ctrl.breakfastMenus,
                          count: ctrl.breakfastCount,
                          showMenu: ctrl.showBreakfastMenu,
                          iconPath:
                              "assets/img/subscription/breakfast_background.jpg",
                          vegSelected: ctrl.breakfastIsVeg,
                          onVegToggle: (v) => ctrl.breakfastIsVeg.value = v,
                          isPremium: ctrl.isPremiumPlanSelected,
                        );

                      case 1:
                        return _subscriptionMealCard(
                          title: "Lunch".tr,
                          subtitle: "Healthy & delicious lunch!",
                          price: ctrl.lunchPrice,
                          nonVegPrice: ctrl.lunchPriceNonVeg,
                          menuList: ctrl.lunchMenus,
                          count: ctrl.lunchCount,
                          showMenu: ctrl.showLunchMenu,
                          iconPath:
                              "assets/img/subscription/lunch_background.jpg",
                          vegSelected: ctrl.lunchIsVeg,
                          onVegToggle: (v) => ctrl.lunchIsVeg.value = v,
                          isPremium: ctrl.isPremiumPlanSelected,
                        );

                      default:
                        return _subscriptionMealCard(
                          title: "Dinner".tr,
                          subtitle: "Light & tasty dinner!",
                          price: ctrl.dinnerPrice,
                          nonVegPrice: ctrl.dinnerPriceNonVeg,
                          menuList: ctrl.dinnerMenus,
                          count: ctrl.dinnerCount,
                          showMenu: ctrl.showDinnerMenu,
                          iconPath:
                              "assets/img/subscription/dinner_background.jpg",
                          vegSelected: ctrl.dinnerIsVeg,
                          onVegToggle: (v) => ctrl.dinnerIsVeg.value = v,
                          isPremium: ctrl.isPremiumPlanSelected,
                        );
                    }
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: _subscriptionPlanCard(context),
              ),
              SliverToBoxAdapter(
                child: FeaturesWidget(),
              )
            ]);
          }),
        )
        // body: Obx(() {
        // if (ctrl.isLoadingMeals.value) {
        //   return const Center(child: CircularProgressIndicator());
        // }
        //   return CustomScrollView(
        //     slivers: [
        //       _buildLocationHeader(context),

        //       // === PINNED TABBAR ===
        //       SliverAppBar(
        //         pinned: true,
        //         floating: true,
        //         backgroundColor: AppColors.splashBackground,
        //         elevation: 0,
        //         automaticallyImplyLeading: false,
        //         toolbarHeight: 30,
        //         flexibleSpace: Container(
        //           padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        //           child: TabBar(
        //             controller: ctrl.tabController,
        //             onTap: (value) => ctrl.changeTabBarView(value),
        //             tabs: [
        //               Container(
        //                 width: MediaQuery.of(context).size.width / 3,
        //                 padding: const EdgeInsets.symmetric(vertical: 12.0),
        //                 child: Center(child: Text('${'Breakfast'.tr}')),
        //               ),
        //               Container(
        //                 width: MediaQuery.of(context).size.width / 3,
        //                 padding: const EdgeInsets.symmetric(vertical: 12.0),
        //                 child: Center(child: Text('${'Lunch'.tr}')),
        //               ),
        //               Container(
        //                 width: MediaQuery.of(context).size.width / 3,
        //                 padding: const EdgeInsets.symmetric(vertical: 12.0),
        //                 child: Center(child: Text('${'Dinner'.tr}')),
        //               ),
        //             ],
        //             labelColor: AppColors.splashBackground,
        //             unselectedLabelColor: AppColors.primary,
        //             labelStyle: GoogleFonts.poppins(
        //               fontSize: 16,
        //               fontWeight: FontWeight.w600,
        //             ),
        //             unselectedLabelStyle: GoogleFonts.poppins(
        //               fontSize: 16,
        //               fontWeight: FontWeight.w600,
        //             ),
        //             indicator: BoxDecoration(
        //               borderRadius: BorderRadius.circular(8.0),
        //               // color: AppColors.primary.withOpacity(0.2),
        //               gradient: LinearGradient(
        //                 colors: [
        //                   AppColors.primaryColororange,
        //                   AppColors.primaryColorLiteorange,
        //                 ],
        //                 begin: Alignment.centerLeft,
        //                 end: Alignment.centerRight,
        //               ),
        //             ),
        //             dividerColor: Colors.transparent,
        //             labelPadding: EdgeInsets.zero,
        //           ),
        //         ),
        //       ),

        //       // === TAB CONTENT (AUTO REFRESHING) ===
        //       SliverToBoxAdapter(
        //         child: GetBuilder<SubscriptionController>(builder: (_) {
        //           int index = ctrl.tabController.index;

        //           if (index == 0) {
        //             return _mealTypeContainers(
        //               context: context,
        //               title: "${'Breakfast'.tr}",
        //               price: ctrl.breakfastPrice,
        //               menuList: ctrl.breakfastMenus,
        //               count: ctrl.breakfastCount,
        //               showMenu: ctrl.showBreakfastMenu,
        //               iconPath:
        //                   "assets/img/subscription/breakfast_background.jpg",
        //               isPremium: ctrl.isPremiumPlanSelected,
        //               vegSelected: ctrl.breakfastIsVeg,
        //               onVegToggle: (value) => ctrl.breakfastIsVeg.value = value,
        //             );
        //           } else if (index == 1) {
        //             return _mealTypeContainers(
        //               context: context,
        //               title: "${'Lunch'.tr}",
        //               price: ctrl.lunchPrice,
        //               menuList: ctrl.lunchMenus,
        //               count: ctrl.lunchCount,
        //               showMenu: ctrl.showLunchMenu,
        //               iconPath: "assets/img/subscription/lunch_background.jpg",
        //               isPremium: ctrl.isPremiumPlanSelected,
        //               vegSelected: ctrl.lunchIsVeg,
        //               onVegToggle: (value) => ctrl.lunchIsVeg.value = value,
        //             );
        //           } else {
        //             return _mealTypeContainers(
        //               context: context,
        //               title: "${'Dinner'.tr}",
        //               price: ctrl.dinnerPrice,
        //               menuList: ctrl.dinnerMenus,
        //               count: ctrl.dinnerCount,
        //               showMenu: ctrl.showDinnerMenu,
        //               iconPath: "assets/img/subscription/dinner_background.jpg",
        //               isPremium: ctrl.isPremiumPlanSelected,
        //               vegSelected: ctrl.dinnerIsVeg,
        //               onVegToggle: (value) => ctrl.dinnerIsVeg.value = value,
        //             );
        //           }
        //         }),
        //       ),

        //       // === PROCEED SECTION ===
        //       Obx(() => ctrl.hasMeals
        //           ? SliverToBoxAdapter(
        //               child: _buildSubscriptionSection(ctrl, context))
        //           : const SliverToBoxAdapter(child: Gap(40)))
        //     ],
        //   );
        // })

        );
  }

  void _showAddressModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressSelectionModal(),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF2E5E1A),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Colors.white, size: 12),
      ),
    );
  }

  String _format(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  String _getMealDisplayPrice({
    required String basePrice,
    required String? nonVegPrice,
    required bool isPremium,
    required bool isVeg,
  }) {
    if (isPremium && !isVeg) {
      final resolvedNonVegPrice = (nonVegPrice ?? '').trim();
      if (resolvedNonVegPrice.isNotEmpty) {
        return resolvedNonVegPrice;
      }
    }
    return basePrice;
  }

  String _getCutOffPrice(String priceText) {
    final trimmed = priceText.trim();
    if (trimmed.isEmpty) return "0.00/day";

    final numericPart = RegExp(r'[-+]?\d+(?:\.\d+)?').firstMatch(trimmed);
    if (numericPart == null) return "0.00/day";

    final value = double.tryParse(numericPart.group(0) ?? '') ?? 0;
    final updatedValue = value + 10;

    return '${updatedValue.toStringAsFixed(2)}/day';
  }

  String _getDurationText(String selectedDuration) {
    if (selectedDuration.isEmpty) {
      return '';
    }
    if (selectedDuration.contains('0-3 days')) {
      return '3 Days Trial';
    } else if (selectedDuration.contains('Weekly')) {
      return '7 Days';
    } else if (selectedDuration.contains('Monthly')) {
      return '30 Days';
    }
    return '';
  }

  ///new code
  Widget _subscriptionHeader(BuildContext context) {
    final homeCtrl = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);

    final locationService = Get.find<LocationService>();

    return SliverToBoxAdapter(
      child: Container(
        color: const Color(0xffFAF6EF),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Back Button
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
            ),

            const SizedBox(width: 14),

            /// Address
            Expanded(
              child: Column(
                children: [
                  Obx(() {
                    final address = homeCtrl.selectedAddress.value;

                    final fullAddress = (address?['fullAddress'] ??
                            locationService.currentAddress.value ??
                            "Select Location")
                        .toString();

                    return InkWell(
                      onTap: () => _showAddressModal(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on,
                            color: AppColors.primaryColororange,
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              fullAddress,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showAddressModal(context),
                            child: const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.keyboard_arrow_down_rounded),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      homeCtrl.setCurrentLocationAsDefault();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.my_location,
                          size: 12,
                          color: Color(0xFF6A9935),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Use Current Location".tr,
                          style: GoogleFonts.poppins(
                            color: Color(0xFF6A9935),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            /// Right Icon
            InkWell(
              onTap: () => Get.toNamed(AppRoutes.subscriptionCart),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.08),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Icon(Icons.shopping_bag_outlined),
                    ),
                    Positioned(
                      right: -5,
                      bottom: -5,
                      child: Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColororange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mealTabs() {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GetBuilder<SubscriptionController>(
          init: ctrl,
          builder: (_) {
            return CustomSlidingSegmentedControl<int>(
              initialValue: ctrl.tabController.index,
              isStretch: true,
              // innerPadding: const EdgeInsets.all(4),
              height: 35,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              thumbDecoration: BoxDecoration(
                color: Color(0xFF2E5E1A),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              children: {
                0: _segmentItem(
                  title: "Breakfast".tr,
                  icon: Icons.wb_sunny_rounded,
                  color: Colors.amber.shade700,
                  selected: ctrl.tabController.index == 0,
                ),
                1: _segmentItem(
                  title: "Lunch".tr,
                  icon: Icons.wb_sunny_outlined,
                  color: Colors.deepOrange,
                  selected: ctrl.tabController.index == 1,
                ),
                2: _segmentItem(
                  title: "Dinner".tr,
                  icon: Icons.nightlight_round,
                  color: Colors.deepPurple,
                  selected: ctrl.tabController.index == 2,
                ),
              },
              onValueChanged: (value) {
                ctrl.tabController.animateTo(value);
                ctrl.update();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _segmentItem({
    required String title,
    required IconData icon,
    required Color color,
    required bool selected,
  }) {
    return Container(
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? Colors.white : color,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  //subscrip[tion meal widget

  Widget _subscriptionMealCard({
    required String title,
    required String subtitle,
    required String price,
    required String? nonVegPrice,
    required List<Menu> menuList,
    required RxInt count,
    required RxBool showMenu,
    required String iconPath,
    required bool isPremium,
    required RxBool vegSelected,
    required ValueChanged<bool> onVegToggle,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color(0xFF2E5E1A),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
          )
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    iconPath,
                    width: 95,
                    height: 95,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Obx(() => Image.asset(
                                vegSelected.value
                                    ? "assets/img/veg_icon.png"
                                    : "assets/img/non_veg_icon.png",
                                height: 18,
                              )),
                          const SizedBox(width: 6),
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF2E5E1A),
                            ),
                          ),
                        ],
                      ),
                      // const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      // const SizedBox(height: 12),
                      Row(
                        children: [
                          CurrencyHelper.getCurrencySymbol(
                            height: 12,
                            width: 12,
                            color: Color(0xffFF6A00),
                          ),
                          Obx(() => Text(
                                _getMealDisplayPrice(
                                  basePrice: price,
                                  nonVegPrice: nonVegPrice,
                                  isPremium: isPremium,
                                  isVeg: vegSelected.value,
                                ),
                                style: GoogleFonts.poppins(
                                  color: const Color(0xffFF6A00),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              )),
                          const SizedBox(width: 12),
                          Obx(() {
                            final displayedPrice = _getMealDisplayPrice(
                              basePrice: price,
                              nonVegPrice: nonVegPrice,
                              isPremium: isPremium,
                              isVeg: vegSelected.value,
                            );
                            final cutOffPrice = _getCutOffPrice(displayedPrice);

                            return CurrencyAmount(
                              amount: cutOffPrice,
                              iconSize: 15,
                              style: GoogleFonts.poppins(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                            );
                          })
                        ],
                      ),
                      const SizedBox(height: 05),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_offer,
                              color: Colors.green,
                              size: 12,
                            ),
                            const SizedBox(width: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "You save ",
                                  style: GoogleFonts.poppins(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                ),
                                CurrencyAmount(
                                  amount: "10",
                                  iconSize: 10,
                                  style: GoogleFonts.poppins(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          if (isPremium)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onVegToggle(true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                vegSelected.value ? Colors.green : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.green,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.eco,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Veg",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: vegSelected.value
                                      ? Colors.white
                                      : Colors.green,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onVegToggle(false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color:
                                !vegSelected.value ? Colors.red : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.red,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.restaurant,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Non-Veg",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: !vegSelected.value
                                      ? Colors.white
                                      : Colors.red,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _circleButton(
                      Icons.remove,
                      () {
                        count.value--;
                      },
                    ),
                    const SizedBox(width: 15),
                    Obx(() => Text(
                          count.value.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                    const SizedBox(width: 15),
                    _circleButton(
                      Icons.add,
                      () {
                        count.value++;
                      },
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    showMenu.toggle();
                  },
                  child: Row(
                    children: [
                      Text(
                        "View Menu",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2E5E1A),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          // const SizedBox(height: 18),
          Divider(
            thickness: 1,
            color: Colors.grey.shade200,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  size: 24,
                  color: Color(0xFF2E5E1A),
                ),
                const SizedBox(width: 8),
                Text(
                  "This Week's Menu",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2E5E1A),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Obx(() {
            final filteredList = isPremium
                ? menuList
                    .where((item) => item.isVeg == vegSelected.value)
                    .toList()
                : menuList;

            return AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: showMenu.value
                  ? SizedBox(
                      height: isPremium ? 330 : 220,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(left: 16, right: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: filteredList.length,
                        itemBuilder: (_, index) {
                          return _weekMenuCard(filteredList[index], isPremium);
                        },
                      ),
                    )
                  : const SizedBox(),
            );
          }),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _weekMenuCard(Menu item, bool showImage) {
    return Container(
      width: 170,
      height: showImage ? 330 : 220,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(2, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              child: Column(
                children: [
                  /// Day
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Color(0xFF2E5E1A),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.day ?? "",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2E5E1A),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  /// Day Number
                  SizedBox(
                    height: 20,
                    child: Text(
                      showImage
                          ? "Day ${item.daysnumber ?? ""}"
                          : "${item.daysnumber ?? ""}",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// Main Dish (Fixed Height)
                  SizedBox(
                    height: 46,
                    child: Center(
                      child: Text(
                        item.mainDish ?? item.name ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// Side Dish (Fixed Height)
                  SizedBox(
                    height: 38,
                    child: Center(
                      child: Text(
                        (item.sideDish ?? "").isEmpty ? "-" : item.sideDish!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showImage)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 120,
                child: (item.image != null && item.image!.isNotEmpty)
                    ? Image.network(
                        item.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 40,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
              ),
            )
          else
            SizedBox.shrink(),
        ],
      ),
    );
  }

  // Widget _weekMenuCard(Menu item) {
  //   return Container(
  //     width: 170,
  //     margin: const EdgeInsets.only(right: 16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(22),
  //       border: Border.all(
  //         color: Colors.grey.shade200,
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(.05),
  //           blurRadius: 10,
  //           offset: const Offset(2, 6),
  //         )
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.center,
  //       children: [
  //         const SizedBox(height: 14),

  //         /// Day
  //         Container(
  //           padding: const EdgeInsets.symmetric(
  //             horizontal: 12,
  //             vertical: 6,
  //           ),
  //           // decoration: BoxDecoration(
  //           //   color: AppColors.primary.withOpacity(.08),
  //           //   borderRadius: BorderRadius.circular(20),
  //           // ),
  //           child: Row(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Icon(
  //                 Icons.calendar_today,
  //                 size: 14,
  //                 color: Color(0xFF2E5E1A),
  //               ),
  //               const SizedBox(width: 5),
  //               Text(
  //                 item.day ?? "",
  //                 style: GoogleFonts.poppins(
  //                   fontWeight: FontWeight.w600,
  //                   color: Color(0xFF2E5E1A),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),

  //         const SizedBox(height: 05),

  //         /// Day Number
  //         Text(
  //           "Day ${item.daysnumber ?? ""}",
  //           style: GoogleFonts.poppins(
  //             fontSize: 13,
  //             color: Colors.grey,
  //           ),
  //         ),

  //         const SizedBox(height: 8),

  //         /// Main Dish
  //         Padding(
  //           padding: const EdgeInsets.symmetric(horizontal: 8),
  //           child: Text(
  //             item.mainDish ?? item.name ?? "",
  //             maxLines: 2,
  //             textAlign: TextAlign.center,
  //             overflow: TextOverflow.ellipsis,
  //             style: GoogleFonts.poppins(
  //               fontWeight: FontWeight.bold,
  //               fontSize: 16,
  //             ),
  //           ),
  //         ),

  //         const SizedBox(height: 6),

  //         /// Side Dish
  //         if ((item.sideDish ?? "").isNotEmpty)
  //           Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 8),
  //             child: Text(
  //               item.sideDish!,
  //               maxLines: 2,
  //               textAlign: TextAlign.center,
  //               overflow: TextOverflow.ellipsis,
  //               style: GoogleFonts.poppins(
  //                 fontSize: 13,
  //                 color: Colors.grey.shade700,
  //               ),
  //             ),
  //           ),

  //         // const Spacer(),

  //         /// Meal Image (fixed size, covers bottom of card)
  //         SizedBox(
  //           height: 120,
  //           width: 170,
  //           child: ClipRRect(
  //             borderRadius: const BorderRadius.only(
  //               bottomLeft: Radius.circular(22),
  //               bottomRight: Radius.circular(22),
  //             ),
  //             child: (item.image != null && item.image!.isNotEmpty)
  //                 ? Image.network(
  //                     item.image!,
  //                     fit: BoxFit.cover,
  //                     width: 170,
  //                     height: 120,
  //                     errorBuilder: (context, error, stackTrace) => Container(
  //                       color: Colors.grey.shade200,
  //                       child: const Center(
  //                         child: Icon(Icons.image_not_supported,
  //                             size: 40, color: Colors.grey),
  //                       ),
  //                     ),
  //                   )
  //                 : Container(
  //                     color: Colors.grey.shade200,
  //                     child: const Center(
  //                       child:
  //                           Icon(Icons.image, size: 40, color: Colors.grey),
  //                     ),
  //                   ),
  //           ),
  //         ),

  //         const SizedBox(height: 10),
  //       ],
  //     ),
  //   );
  // }

//duration option slecteion widgets

  Widget _subscriptionPlanCard(BuildContext context) {
    final ctrl = Get.isRegistered<SubscriptionController>(tag: 'subscription')
        ? Get.find<SubscriptionController>(tag: 'subscription')
        : Get.put(SubscriptionController(),
            tag: 'subscription', permanent: true);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 12,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose Your Plan",
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final options =
                ctrl.subscriptionDetail.value?.data?.durationOptions ?? [];

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: options.map((option) {
                final selected = ctrl.selectedDuration.value == option.label;

                return GestureDetector(
                  onTap: () {
                    ctrl.selectedDuration.value = option.label ?? "";

                    ctrl.selectedDurationOptionId.value = option.id;

                    ctrl.autoSelectDateRange();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 05,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? Color(0xFFE8F4DD) : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: selected ? Color(0xFF2E5E1A) : Colors.black,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 14,
                          color: selected ? Color(0xFF2E5E1A) : Colors.black,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          option.label ?? "",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: selected ? Color(0xFF2E5E1A) : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 10),
          Obx(() {
            if (ctrl.selectedDuration.value.isEmpty) {
              return const SizedBox();
            }

            return Center(
              child: Container(
                width: 250,
                padding: const EdgeInsets.all(0),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9D978),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _DashedBorderPainter(
                            color: Color(0xFF2E5E1A),
                            strokeWidth: 2,
                            radius: 12,
                            dashLength: 10,
                            gapLength: 5,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 0),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/img/subscription/sub_meal_optionStart.png",
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Center(
                                child: Text(
                                  _getDurationText(
                                    ctrl.selectedDuration.value,
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            Image.asset(
                              "assets/img/subscription/sub_meal_optionEnd.png",
                              height: 50,
                              width: 50,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          // const SizedBox(height: 10),
          Container(
            // decoration: BoxDecoration(
            //   color: Colors.grey.shade50,
            //   borderRadius: BorderRadius.circular(18),
            // ),
            child: Row(
              children: [
                Image.asset(
                  "assets/img/subscription/sub_meal_calender.png",
                  height: 50,
                  width: 50,
                ),
                Expanded(
                  child: Obx(() {
                    return SwitchListTile(
                      value: ctrl.excludeWeekends.value,
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.all(2),
                      title: Text(
                        "Exclude Saturday & Sunday".tr,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        "No meals will be delivered on weekends",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                        ),
                      ),
                      onChanged: (v) {
                        ctrl.excludeWeekends.value = v;

                        ctrl.updateDateRangeForExcludeWeekends();
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
          // const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () {
                ctrl.openCalendar(context);
              },
              icon: const Icon(Icons.calendar_month, color: Colors.white),
              label: Text(
                "Choose your dates".tr,
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (ctrl.selectedDateRange.value == null) {
              return Text(
                "No dates selected".tr,
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                ),
              );
            }

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_available,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "${_format(ctrl.selectedDateRange.value!.start)}  -  ${_format(ctrl.selectedDateRange.value!.end)}",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: ctrl.selectedDateRange.value == null
                  ? null
                  : () async {
                      final StorageService storageService =
                          Get.find<StorageService>();
                      if (!storageService.isLoggedIn()) {
                        Get.off(() => const LoginScreen());
                        return;
                      }

                      if (!ctrl.ensureAddressSelected(context)) {
                        return;
                      }

                      await ctrl.createSubscription(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "Proceed".tr,
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double gapLength;

  const _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.gapLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final path = Path()..addRRect(rrect);
    final dashedPath = _createDashedPath(path, dashLength, gapLength);
    canvas.drawPath(dashedPath, paint);
  }

  Path _createDashedPath(Path source, double dashLength, double gapLength) {
    final path = Path();
    final metrics = source.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = distance + dashLength;
        path.addPath(metric.extractPath(distance, end), Offset.zero);
        distance = end + gapLength;
      }
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
