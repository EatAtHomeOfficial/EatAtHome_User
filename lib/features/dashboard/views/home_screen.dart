import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:logger/web.dart';
import '../../../core/controllers/dashboard_controller.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/data/services/location_service.dart';
import '../../../core/routes/app_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/animation_helpers.dart';

import '../../../core/utils/widgets/locationList_modal.dart';
import '../widgets/SearchContainerWidget.dart';
import '../widgets/containerShimmer.dart';
import '../widgets/fooditemCard.dart';

import '../widgets/home_feature_widget.dart';
import '../widgets/home_location_widget.dart';
import '../widgets/home_title_text_area.dart';
import '../widgets/horizontalShimmerEffect.dart';

import '../widgets/kitchen_food_card.dart';
import '../widgets/orderTabs_widget.dart';
import 'drawer.dart';

class HomeScreen extends StatelessWidget {
  final int initialIndex;
  HomeScreen({Key? key, required this.initialIndex}) : super(key: key);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showAddressModal(BuildContext context) {
    final controller = Get.find<HomeController>();
    controller.fetchAddresses();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressSelectionModal(),
    );
  }

  void _openEndDrawer() {
    Logger().i("Opening end drawer");
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    //  final controller = Get.find<HomeController>();
    Logger().i('Initial index received: $initialIndex');

    // Check if controller already exists, if so update the tab index, otherwise create it
    late HomeController controller;
    if (Get.isRegistered<HomeController>()) {
      controller = Get.find<HomeController>();
      // Update the initial tab if it's different from current
      if (controller.initialTab != initialIndex) {
        controller.initialTab = initialIndex;
        controller.setInitialIndex(initialIndex);
      }
    } else {
      controller =
          Get.put(HomeController(initialTab: initialIndex), permanent: true);
    }

    final DashboardController dashboardController =
        Get.find<DashboardController>();
    final LocationService locationService = Get.find<LocationService>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<HomeController>()) {
        controller.fetchAddresses();
      }
    });

    final ScrollController scrollController = ScrollController();

    // Track scroll direction to hide/show BottomAppBar
    double lastOffset = 0.0;
    scrollController.addListener(() {
      if (dashboardController.currentIndex.value == 1) {
        final currentOffset = scrollController.offset;
        final scrollDelta = currentOffset - lastOffset;

        // Only update if scroll movement is significant
        if (scrollDelta.abs() > 10) {
          // Scrolling down (positive delta) - hide bottom bar after threshold
          if (scrollDelta > 0 && currentOffset > 50) {
            dashboardController.updateBottomBarVisibility(false);
          }
          // Scrolling up (negative delta) - show bottom bar immediately
          else if (scrollDelta < 0) {
            dashboardController.updateBottomBarVisibility(true);
          }
          // At the top - always show
          else if (currentOffset <= 50) {
            dashboardController.updateBottomBarVisibility(true);
          }

          lastOffset = currentOffset;
        }
      }
    });

    // controller.changeTab(initialIndex);
    // Logger().i("current address in home screen : ${locationService.currentAddress.value}");

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const SideDrawer(),
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/img/homescreen/home_backgroun.jpg",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap(10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DeliveryLocationCard(
                          onTap: () => _showAddressModal(context),
                          controller: controller,
                          locationService: locationService,
                        ),
                        InkWell(
                          onTap: () => _openEndDrawer(),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Center(
                              child: Icon(
                                Icons.person_2_outlined,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    HomeTitleTextArea(
                      controller: controller,
                    ),
                    Gap(10),
                    HomeFeaturesWidget(
                      items: const [
                        FeatureItem(
                          icon: "assets/img/subscription/sub_feature_01.png",
                          title: "Hygienic Kitchens",
                        ),
                        FeatureItem(
                          icon: "assets/img/subscription/sub_feature_02.png",
                          title: "On-time Delivery",
                        ),
                        FeatureItem(
                          icon: "assets/img/subscription/sub_feature_03.png",
                          title: "No Preservatives",
                        ),
                      ],
                    ),
                    Gap(20),
                    SearchHeaderWidget(
                      controller: controller,
                      onSearchTap: () {
                        Get.toNamed(AppRoutes.search);
                      },
                    ),
                    Gap(10),
                    OrderBookingWidget(
                      controller: controller,
                    ),
                    Obx(
                      () => Visibility(
                        visible: !controller.isLoading.value &&
                            controller.trendingKitchens.isNotEmpty,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Trendings 🔥",
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF2B2118),
                                  height: 1,
                                ),
                              ),
                            ),
                            Gap(10),
                            SlideInAnimation(
                              delay: const Duration(milliseconds: 200),
                              beginOffset: const Offset(0, 0.1),
                              child: SizedBox(
                                height: 200,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  itemCount: controller.trendingKitchens.length,
                                  separatorBuilder: (_, __) => const Gap(10),
                                  itemBuilder: (_, index) {
                                    final item =
                                        controller.trendingKitchens[index];

                                    return FoodItemCard(
                                      kitchen: item,
                                    );
                                  },
                                ),
                              ),
                            ),
                            Gap(10),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Top Home Kitchens near you",
                            style: GoogleFonts.dmSerifDisplay(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF2B2118),
                              height: 1,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Get.toNamed(AppRoutes.kitchenList);
                            // _openEndDrawer();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              padding: EdgeInsets.only(bottom: 1),
                              decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                color: AppColors.primary,
                                width: 1.0,
                              ))),
                              child: Text(
                                "view_all".tr,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                    fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Obx(
                      () {
                        if (controller.isLoading.value) {
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 4,
                            separatorBuilder: (_, __) => const Gap(18),
                            itemBuilder: (_, __) {
                              return const KitchenCardShimmer();
                            },
                          );
                        }

                        if (controller.popularKitchens.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 30),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.store_rounded,
                                    size: 60,
                                    color: AppColors.primary.withOpacity(0.6),
                                  ),
                                  const Gap(16),
                                  Text(
                                    "Home kitchens coming to\nyour locality soon!",
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF2B2118),
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.only(top: 10),
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.popularKitchens.length,
                          separatorBuilder: (_, __) => const Gap(18),
                          itemBuilder: (_, index) {
                            final restaurant =
                                controller.popularKitchens[index];

                            return KitchenFoodCard(
                              restaurant: restaurant,
                              kitchenDistanceFuture:
                                  controller.calculateDisplayDistance(
                                restaurant.latitude!,
                                restaurant.longitude!,
                                restaurant.name ?? '',
                              ),
                            );
                          },
                        );
                      },
                    ),
                    Gap(20), // bottom breathing room
                  ],
                ),
              ),
            ),
          ),
          // Positioned(
          //   top: 40,
          //   left: 00,
          //   right: 10,
          //   child: Column(
          //     children: [
          //       Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           DeliveryLocationCard(
          //             onTap: () => _showAddressModal(context),
          //             controller: controller,
          //             locationService: locationService,
          //           ),
          //           CircleAvatar(
          //               radius: 20,
          //               backgroundColor: Colors.white,
          //               child: Center(
          //                 child: Icon(
          //                   Icons.person_2_outlined,
          //                   color: Colors.black,
          //                 ),
          //               ))
          //         ],
          //       ),
          //       HomeTitleTextArea(
          //         controller: controller,
          //       ),
          //       Gap(10),
          //       HomeFeaturesWidget(
          //         items: const [
          //           FeatureItem(
          //             icon: "assets/img/subscription/sub_feature_01.png",
          //             title: "Hygienic Kitchens",
          //           ),
          //           FeatureItem(
          //             icon: "assets/img/subscription/sub_feature_02.png",
          //             title: "On-time Delivery",
          //           ),
          //           FeatureItem(
          //             icon: "assets/img/subscription/sub_feature_03.png",
          //             title: "No Preservatives",
          //           ),
          //         ],
          //       ),
          //     ],
          //   ),
          // ),
          // Positioned.fill(
          //   top: height * 0.25,
          //   left: 16,
          //   right: 16,
          //   child: SingleChildScrollView(
          //     physics: const BouncingScrollPhysics(),
          //     child: Column(
          //       children: [
          //         SearchHeaderWidget(
          //           controller: controller,
          //           onSearchTap: () {
          //             Get.toNamed(AppRoutes.search);
          //           },
          //         ),
          //         Gap(10),
          //         OrderBookingWidget(
          //           controller: controller,
          //         ),
          //         Align(
          //           alignment: Alignment.centerLeft,
          //           child: Text(
          //             "Today's Specials 🔥",
          //             style: GoogleFonts.dmSerifDisplay(
          //               fontSize: 15,
          //               fontWeight: FontWeight.w900,
          //               color: const Color(0xFF2B2118),
          //               height: 1,
          //             ),
          //           ),
          //         ),
          //         Gap(10),
          //         Obx(
          //           () => SlideInAnimation(
          //             delay: const Duration(milliseconds: 200),
          //             beginOffset: const Offset(0, 0.1),
          //             child: SizedBox(
          //               height: 200,
          //               child: controller.isLoading.value
          //                   ? HorizontalShimmerEffect()
          //                   : controller.trendingKitchens.isEmpty
          //                       ? Center(
          //                           child: Text("No Today's Specials"),
          //                         )
          //                       : ListView.separated(
          //                           scrollDirection: Axis.horizontal,
          //                           padding: EdgeInsets.symmetric(vertical: 10),
          //                           itemCount: controller.trendingKitchens.length,
          //                           separatorBuilder: (_, __) => const Gap(10),
          //                           itemBuilder: (_, index) {
          //                             final item =
          //                                 controller.trendingKitchens[index];

          //                             return FoodItemCard(
          //                               kitchen: item,
          //                             );
          //                           },
          //                         ),
          //             ),
          //           ),
          //         ),
          //         Gap(10),
          //         Align(
          //           alignment: Alignment.centerLeft,
          //           child: Text(
          //             "Top Home Kitchens near you",
          //             style: GoogleFonts.dmSerifDisplay(
          //               fontSize: 15,
          //               fontWeight: FontWeight.w900,
          //               color: const Color(0xFF2B2118),
          //               height: 1,
          //             ),
          //           ),
          //         ),
          //         Obx(
          //           () {
          //             if (controller.isLoading.value) {
          //               return ListView.separated(
          //                 shrinkWrap: true,
          //                 physics: const NeverScrollableScrollPhysics(),
          //                 itemCount: 4,
          //                 separatorBuilder: (_, __) => const Gap(18),
          //                 itemBuilder: (_, __) {
          //                   return const KitchenCardShimmer();
          //                 },
          //               );
          //             }

          //             if (controller.popularKitchens.isEmpty) {
          //               return const Center(
          //                 child: Padding(
          //                   padding: EdgeInsets.symmetric(vertical: 30),
          //                   child: Text(
          //                     "No Kitchens Available",
          //                   ),
          //                 ),
          //               );
          //             }

          //             return ListView.separated(
          //               shrinkWrap: true,
          //               padding: EdgeInsets.only(top: 10),
          //               physics: const NeverScrollableScrollPhysics(),
          //               itemCount: controller.popularKitchens.length,
          //               separatorBuilder: (_, __) => const Gap(18),
          //               itemBuilder: (_, index) {
          //                 final restaurant = controller.popularKitchens[index];

          //                 return KitchenFoodCard(
          //                   restaurant: restaurant,
          //                 );
          //               },
          //             );
          //           },
          //         ),
          //       ],
          //     ),
          //   ),
          // )
        ],
      ),
    );

    // return DefaultTabController(
    //   length: 2,
    //   child:
    //       //  Builder(
    //       //   builder: (innerContext) =>
    //       Scaffold(
    //     key: _scaffoldKey,
    //     backgroundColor: AppColors.splashBackground,
    //     // drawer: SideDrawer(),
    //     endDrawer: const SideDrawer(),
    //     body: Stack(
    //       children: [
    //         CustomScrollView(
    //           controller: scrollController,
    //           slivers: [
    //             // Gradient Container for Top Content
    //             SliverToBoxAdapter(
    //               child: FadeInAnimation(
    //                 delay: const Duration(milliseconds: 100),
    //                 duration: const Duration(milliseconds: 600),
    //                 curve: Curves.easeOutCubic,
    //                 child: Container(
    //                   padding: EdgeInsets.only(
    //                       top: MediaQuery.of(context).padding.top),
    //                   decoration: BoxDecoration(
    //                     borderRadius: const BorderRadius.only(
    //                       bottomLeft: Radius.circular(20),
    //                       bottomRight: Radius.circular(20),
    //                     ),
    //                     gradient: LinearGradient(
    //                       colors: [
    //                         AppColors.primaryColororange,
    //                         AppColors.primaryColorLiteorange,
    //                         AppColors.splashBackground,
    //                         AppColors.primaryColorLiteorange,
    //                       ],
    //                       begin: Alignment.topCenter,
    //                       end: Alignment.bottomCenter,
    //                     ),
    //                   ),
    //                   child: Padding(
    //                     padding: const EdgeInsets.symmetric(
    //                         horizontal: 12, vertical: 8),
    //                     child: Column(
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         // Location and Profile Icons
    //                         Row(
    //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                           children: [
    //                             InkWell(
    //                               onTap: () => _showAddressModal(context),
    //                               child: Row(
    //                                 children: [
    //                                   Icon(
    //                                     Icons.location_on_rounded,
    //                                     size: 30,
    //                                     color: AppColors.splashBackground,
    //                                   ),
    //                                   const Gap(8),
    //                                   Column(
    //                                     crossAxisAlignment:
    //                                         CrossAxisAlignment.start,
    //                                     mainAxisSize: MainAxisSize.min,
    //                                     children: [
    //                                       SizedBox(
    //                                         width: width * 0.55,
    //                                         child: Obx(() => Text(
    //                                               controller.selectedLocality
    //                                                       .value.isNotEmpty
    //                                                   ? controller
    //                                                       .selectedLocality
    //                                                       .value
    //                                                   : locationService
    //                                                       .currentLocality
    //                                                       .value,
    //                                               style: GoogleFonts.poppins(
    //                                                   color: AppColors
    //                                                       .splashBackground,
    //                                                   fontSize: 16,
    //                                                   fontWeight:
    //                                                       FontWeight.w700),
    //                                               overflow:
    //                                                   TextOverflow.ellipsis,
    //                                             )),
    //                                       ),
    //                                       SizedBox(
    //                                         width: width * 0.55,
    //                                         child: Obx(() => Text(
    //                                               controller
    //                                                           .selectedAddress
    //                                                           .value?[
    //                                                               'fullAddress']
    //                                                           ?.isNotEmpty ==
    //                                                       true
    //                                                   ? controller
    //                                                       .selectedAddress
    //                                                       .value!['fullAddress']
    //                                                   : locationService
    //                                                       .currentAddress.value,
    //                                               style: GoogleFonts.poppins(
    //                                                   color: AppColors
    //                                                       .splashBackground
    //                                                       .withOpacity(0.8),
    //                                                   fontSize: 12,
    //                                                   fontWeight:
    //                                                       FontWeight.w500),
    //                                               overflow:
    //                                                   TextOverflow.ellipsis,
    //                                             )),
    //                                       ),
    //                                     ],
    //                                   ),
    //                                 ],
    //                               ),
    //                             ),
    //                             Row(
    //                               children: [
    //                                 InkWell(
    //                                   onTap: () => _showAddressModal(context),
    //                                   child: Icon(
    //                                     Icons.keyboard_arrow_down,
    //                                     color: AppColors.splashBackground,
    //                                     size: 24,
    //                                   ),
    //                                 ),
    //                                 const Gap(12),
    //                                 GestureDetector(
    //                                   onTap: () => _openEndDrawer(),
    //                                   child: CircleAvatar(
    //                                     radius: 20,
    //                                     backgroundColor: AppColors
    //                                         .splashBackground
    //                                         .withOpacity(0.5),
    //                                     child: Obx(() => controller.userName !=
    //                                                 null &&
    //                                             controller.userName!.isNotEmpty
    //                                         ? Text(
    //                                             controller.userName!.value[0]
    //                                                 .toUpperCase(),
    //                                             style: GoogleFonts.poppins(
    //                                               fontSize: 24,
    //                                               fontWeight: FontWeight.bold,
    //                                               color: AppColors.primary,
    //                                             ),
    //                                           )
    //                                         : Icon(Icons.person,
    //                                             color: AppColors.primary,
    //                                             size: 24)),
    //                                     // child: Icon(
    //                                     //   Icons.person,
    //                                     //   color: AppColors.blackColor,
    //                                     //   size: 24,
    //                                     // ),
    //                                   ),
    //                                 ),
    //                               ],
    //                             ),
    //                           ],
    //                         ),
    //                         const Gap(10),
    //                         // Search Bar and Veg Toggle
    //                         Row(
    //                           children: [
    //                             Expanded(
    //                               child: InkWell(
    //                                 onTap: () {
    //                                   Get.toNamed(AppRoutes.search);
    //                                 },
    //                                 child: Container(
    //                                   height: 35,
    //                                   decoration: BoxDecoration(
    //                                     borderRadius:
    //                                         BorderRadius.circular(6.0),
    //                                     color: Colors.white,
    //                                     border: Border.all(
    //                                       color: AppColors.splashBackground,
    //                                       width: 0.5,
    //                                     ),
    //                                   ),
    //                                   child: Row(
    //                                     crossAxisAlignment:
    //                                         CrossAxisAlignment.center,
    //                                     children: [
    //                                       const SizedBox(width: 5),
    //                                       Icon(
    //                                         Icons.search,
    //                                         color: AppColors.blackColor,
    //                                       ),
    //                                       const SizedBox(width: 5),
    //                                       Expanded(
    //                                         child: Text(
    //                                           'search_for_kitchens_or_foods'.tr,
    //                                           style: GoogleFonts.poppins(
    //                                             color: AppColors.blackColor
    //                                                 .withOpacity(0.3),
    //                                             fontWeight: FontWeight.w700,
    //                                             fontSize: 11,
    //                                           ),
    //                                           overflow: TextOverflow.ellipsis,
    //                                         ),
    //                                       ),
    //                                     ],
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                             const SizedBox(width: 12),
    //                             Row(
    //                               mainAxisSize: MainAxisSize.min,
    //                               children: [
    //                                 Flexible(
    //                                   child: Text(
    //                                     "veg_mode".tr,
    //                                     style: GoogleFonts.poppins(
    //                                       fontSize: 14,
    //                                       color: Colors.white,
    //                                       fontWeight: FontWeight.w600,
    //                                     ),
    //                                     overflow: TextOverflow.ellipsis,
    //                                   ),
    //                                 ),
    //                                 const SizedBox(width: 8),
    //                                 Obx(
    //                                   () => FlutterSwitch(
    //                                     width: 60,
    //                                     height: 25,
    //                                     showOnOff: true,
    //                                     activeTextColor: Colors.white,
    //                                     inactiveTextColor: AppColors.blackColor
    //                                         .withOpacity(0.5),
    //                                     activeColor: AppColors.green1,
    //                                     inactiveColor:
    //                                         AppColors.splashBackground,
    //                                     value: controller.toggleValue.value,
    //                                     activeText: "VEG".tr,
    //                                     inactiveText: "VEG".tr,
    //                                     valueFontSize: 12.0,
    //                                     activeTextFontWeight: FontWeight.w400,
    //                                     inactiveTextFontWeight: FontWeight.w400,
    //                                     toggleSize: 15,
    //                                     activeToggleColor: Colors.white,
    //                                     inactiveToggleColor: AppColors
    //                                         .blackColor
    //                                         .withOpacity(0.5),
    //                                     onToggle: (val) async {
    //                                       controller.handleVegToggle(
    //                                           context, val);
    //                                     },
    //                                   ),
    //                                 ),
    //                               ],
    //                             ),
    //                           ],
    //                         ),
    //                         const Gap(10),
    //                         // Order Now and Pre Order Tabs
    //                         Obx(() => CustomSlidingSegmentedControl<int>(
    //                               isStretch: true,
    //                               initialValue:
    //                                   controller.currentTabIndex.value,
    //                               height: 50,
    //                               children: {
    //                                 0: Row(
    //                                   children: [
    //                                     Image.asset(
    //                                       "assets/img/order_now.png",
    //                                       height: 20,
    //                                       width: 20,
    //                                       color: controller
    //                                                   .currentTabIndex.value ==
    //                                               0
    //                                           ? Colors.white
    //                                           : AppColors.primary,
    //                                     ),
    //                                     Gap(5),
    //                                     Column(
    //                                       mainAxisAlignment:
    //                                           MainAxisAlignment.center,
    //                                       crossAxisAlignment:
    //                                           CrossAxisAlignment.center,
    //                                       children: [
    //                                         Text(
    //                                           "60 Minutes".tr,
    //                                           style: GoogleFonts.poppins(
    //                                             color: controller
    //                                                         .currentTabIndex
    //                                                         .value ==
    //                                                     0
    //                                                 ? Colors.white
    //                                                 : AppColors.primary,
    //                                             fontWeight: FontWeight.bold,
    //                                             fontSize: 18,
    //                                           ),
    //                                         ),
    //                                         Text(
    //                                           "Fresh Home Foods in 60 mins".tr,
    //                                           style: GoogleFonts.poppins(
    //                                             color: controller
    //                                                         .currentTabIndex
    //                                                         .value ==
    //                                                     0
    //                                                 ? Colors.white
    //                                                 : AppColors.primary,
    //                                             fontWeight: FontWeight.w400,
    //                                             fontSize: 9,
    //                                           ),
    //                                         ),
    //                                       ],
    //                                     ),
    //                                   ],
    //                                 ),
    //                                 1: Row(
    //                                   children: [
    //                                     Image.asset(
    //                                       "assets/img/order_later.png",
    //                                       height: 20,
    //                                       width: 20,
    //                                       color: controller
    //                                                   .currentTabIndex.value ==
    //                                               1
    //                                           ? Colors.white
    //                                           : AppColors.primary,
    //                                     ),
    //                                     Gap(5),
    //                                     Expanded(
    //                                       child: Column(
    //                                         mainAxisAlignment:
    //                                             MainAxisAlignment.center,
    //                                         crossAxisAlignment:
    //                                             CrossAxisAlignment.center,
    //                                         children: [
    //                                           Text(
    //                                             "3+ Hrs".tr,
    //                                             textAlign: TextAlign.left,
    //                                             style: GoogleFonts.poppins(
    //                                               color: controller
    //                                                           .currentTabIndex
    //                                                           .value ==
    //                                                       1
    //                                                   ? Colors.white
    //                                                   : AppColors.primary,
    //                                               fontWeight: FontWeight.bold,
    //                                               fontSize: 18,
    //                                             ),
    //                                             overflow: TextOverflow.ellipsis,
    //                                           ),
    //                                           Text(
    //                                             "#${"Exclusively Made for you".tr}",
    //                                             style: GoogleFonts.poppins(
    //                                               color: controller
    //                                                           .currentTabIndex
    //                                                           .value ==
    //                                                       1
    //                                                   ? Colors.white
    //                                                   : AppColors.primary,
    //                                               fontWeight: FontWeight.bold,
    //                                               fontSize: 9,
    //                                             ),
    //                                             overflow: TextOverflow.ellipsis,
    //                                           ),
    //                                         ],
    //                                       ),
    //                                     ),
    //                                   ],
    //                                 ),
    //                               },
    //                               decoration: BoxDecoration(
    //                                 color: AppColors.splashBackground,
    //                                 borderRadius: BorderRadius.circular(8),
    //                                 border: Border.all(
    //                                   color: AppColors.primaryColorLiteorange,
    //                                   width: 1,
    //                                 ),
    //                               ),
    //                               thumbDecoration: BoxDecoration(
    //                                 color: AppColors.primary,
    //                                 borderRadius: BorderRadius.circular(8),
    //                                 gradient: LinearGradient(
    //                                   colors: [
    //                                     AppColors.primaryColororange,
    //                                     AppColors.primaryColorLiteorange,
    //                                   ],
    //                                 ),
    //                                 boxShadow: [
    //                                   BoxShadow(
    //                                     color: Colors.black.withOpacity(0.3),
    //                                     blurRadius: 4.0,
    //                                     spreadRadius: 1.0,
    //                                     offset: const Offset(0.0, 5.0),
    //                                   ),
    //                                 ],
    //                               ),
    //                               duration: const Duration(milliseconds: 300),
    //                               curve: Curves.easeInToLinear,
    //                               onValueChanged: (value) {
    //                                 controller.changeTab(value);
    //                                 Logger().i('Selected tab: $value');
    //                               },
    //                             )),
    //                         // Day Selection (Today/Tomorrow)
    //                         Obx(
    //                           () => Visibility(
    //                             visible: controller.currentTabIndex.value == 1,
    //                             child: Padding(
    //                               padding: const EdgeInsets.only(top: 10),
    //                               child: Row(
    //                                 mainAxisAlignment:
    //                                     MainAxisAlignment.spaceBetween,
    //                                 children: day.map((d) {
    //                                   return InkWell(
    //                                     onTap: () {
    //                                       controller.changeDay(d);
    //                                       Logger().i('Selected day: $d');
    //                                     },
    //                                     child: Container(
    //                                       width: (width - 60) / day.length,
    //                                       decoration: BoxDecoration(
    //                                         color: controller
    //                                                     .selectedDay.value ==
    //                                                 d
    //                                             ? AppColors.primary
    //                                             : AppColors.splashBackground,
    //                                         borderRadius:
    //                                             BorderRadius.circular(10),
    //                                         boxShadow: controller
    //                                                     .selectedDay.value !=
    //                                                 d
    //                                             ? [
    //                                                 BoxShadow(
    //                                                   color: Colors.black
    //                                                       .withOpacity(0.1),
    //                                                   blurRadius: 4,
    //                                                   offset:
    //                                                       const Offset(8, 8),
    //                                                 ),
    //                                               ]
    //                                             : [],
    //                                       ),
    //                                       height: 40,
    //                                       child: Center(
    //                                         child: Text(
    //                                           d.tr,
    //                                           style: GoogleFonts.poppins(
    //                                             color: controller.selectedDay
    //                                                         .value ==
    //                                                     d
    //                                                 ? Colors.white
    //                                                 : AppColors.primary,
    //                                             fontSize: 16,
    //                                             fontWeight: FontWeight.w600,
    //                                           ),
    //                                         ),
    //                                       ),
    //                                     ),
    //                                   );
    //                                 }).toList(),
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                         const Gap(10),
    //                         // Horizontal Card List (Trending Kitchens)
    //                         Obx(() => SlideInAnimation(
    //                               delay: const Duration(milliseconds: 200),
    //                               beginOffset: const Offset(0.0, 0.1),
    //                               child: Container(
    //                                 margin: const EdgeInsets.only(
    //                                     top: 10, bottom: 10),
    //                                 height: 180,
    //                                 width: width,
    //                                 child: controller.isLoading.value
    //                                     ? HorizontalShimmerEffect()
    //                                     : controller.trendingKitchens.isEmpty
    //                                         ? Center(
    //                                             child: Text(
    //                                                 'No trending items available'))
    //                                         : ListView.separated(
    //                                             itemCount: controller
    //                                                 .trendingKitchens.length,
    //                                             scrollDirection:
    //                                                 Axis.horizontal,
    //                                             itemBuilder: (context, index) {
    //                                               final kitchen = controller
    //                                                   .trendingKitchens[index];
    //                                               return InkWell(
    //                                                 onTap: () {
    //                                                   Get.toNamed(
    //                                                     AppRoutes.kitchenDetail,
    //                                                     arguments: {
    //                                                       "kitchen_id": kitchen
    //                                                           .restaurantId
    //                                                     },
    //                                                   );
    //                                                 },
    //                                                 child: Container(
    //                                                   decoration: BoxDecoration(
    //                                                     borderRadius:
    //                                                         BorderRadius
    //                                                             .circular(10),
    //                                                   ),
    //                                                   width: 130,
    //                                                   child: Card(
    //                                                     shape:
    //                                                         RoundedRectangleBorder(
    //                                                       borderRadius:
    //                                                           BorderRadius
    //                                                               .circular(12),
    //                                                     ),
    //                                                     color: Colors.white,
    //                                                     child: Column(
    //                                                       crossAxisAlignment:
    //                                                           CrossAxisAlignment
    //                                                               .start,
    //                                                       children: [
    //                                                         Container(
    //                                                           height: 100,
    //                                                           width: double
    //                                                               .infinity,
    //                                                           decoration:
    //                                                               BoxDecoration(
    //                                                             borderRadius:
    //                                                                 BorderRadius
    //                                                                     .only(
    //                                                               topLeft: Radius
    //                                                                   .circular(
    //                                                                       12),
    //                                                               topRight: Radius
    //                                                                   .circular(
    //                                                                       12),
    //                                                             ),
    //                                                             image:
    //                                                                 DecorationImage(
    //                                                               image: CachedNetworkImageProvider(kitchen
    //                                                                       .media
    //                                                                       .isNotEmpty
    //                                                                   ? kitchen
    //                                                                           .media
    //                                                                           .first
    //                                                                           .url ??
    //                                                                       ''
    //                                                                   : ''),
    //                                                               fit: BoxFit
    //                                                                   .cover,
    //                                                               onError: (error,
    //                                                                       stackTrace) =>
    //                                                                   AssetImage(
    //                                                                       'assets/img/user.png'),
    //                                                             ),
    //                                                           ),
    //                                                           child: Align(
    //                                                             alignment:
    //                                                                 Alignment
    //                                                                     .topRight,
    //                                                             child:
    //                                                                 IntrinsicWidth(
    //                                                               child:
    //                                                                   Container(
    //                                                                 padding: EdgeInsets.symmetric(
    //                                                                     horizontal:
    //                                                                         10,
    //                                                                     vertical:
    //                                                                         5),
    //                                                                 margin: EdgeInsets.only(
    //                                                                     right:
    //                                                                         10,
    //                                                                     top:
    //                                                                         10),
    //                                                                 decoration:
    //                                                                     BoxDecoration(
    //                                                                   borderRadius:
    //                                                                       BorderRadius.circular(
    //                                                                           8),
    //                                                                   gradient:
    //                                                                       LinearGradient(
    //                                                                     colors: [
    //                                                                       AppColors
    //                                                                           .primaryColororange,
    //                                                                       AppColors
    //                                                                           .primaryColorLiteorange,
    //                                                                     ],
    //                                                                   ),
    //                                                                 ),
    //                                                                 child: Row(
    //                                                                   mainAxisSize:
    //                                                                       MainAxisSize
    //                                                                           .min,
    //                                                                   children: [
    //                                                                     CurrencyHelper
    //                                                                         .getCurrencySymbol(
    //                                                                       height:
    //                                                                           12,
    //                                                                       width:
    //                                                                           12,
    //                                                                       color:
    //                                                                           AppColors.splashBackground,
    //                                                                     ),
    //                                                                     Text(
    //                                                                       "${kitchen.price.toString()}",
    //                                                                       style: GoogleFonts.poppins(
    //                                                                           color: AppColors.splashBackground,
    //                                                                           fontSize: 10),
    //                                                                     ),
    //                                                                   ],
    //                                                                 ),
    //                                                               ),
    //                                                             ),
    //                                                           ),
    //                                                         ),
    //                                                         Gap(5),
    //                                                         Padding(
    //                                                           padding:
    //                                                               const EdgeInsets
    //                                                                   .symmetric(
    //                                                                   horizontal:
    //                                                                       8.0),
    //                                                           child: Text(
    //                                                             kitchen.restaurant!
    //                                                                     .name ??
    //                                                                 "N/A",
    //                                                             style:
    //                                                                 GoogleFonts
    //                                                                     .poppins(
    //                                                               fontSize: 14,
    //                                                               color: Colors
    //                                                                   .black,
    //                                                               fontWeight:
    //                                                                   FontWeight
    //                                                                       .bold,
    //                                                             ),
    //                                                             maxLines: 2,
    //                                                             overflow:
    //                                                                 TextOverflow
    //                                                                     .clip,
    //                                                           ),
    //                                                         ),
    //                                                         Gap(5),
    //                                                         Padding(
    //                                                           padding:
    //                                                               const EdgeInsets
    //                                                                   .symmetric(
    //                                                                   horizontal:
    //                                                                       8.0),
    //                                                           child: Text(
    //                                                             kitchen.name ??
    //                                                                 "N/A",
    //                                                             style:
    //                                                                 GoogleFonts
    //                                                                     .poppins(
    //                                                               fontSize: 12,
    //                                                               color: Colors
    //                                                                   .grey,
    //                                                               fontWeight:
    //                                                                   FontWeight
    //                                                                       .normal,
    //                                                             ),
    //                                                             maxLines: 1,
    //                                                             overflow:
    //                                                                 TextOverflow
    //                                                                     .ellipsis,
    //                                                           ),
    //                                                         ),
    //                                                       ],
    //                                                     ),
    //                                                   ),
    //                                                 ),
    //                                               );
    //                                             },
    //                                             separatorBuilder:
    //                                                 (context, index) => Gap(10),
    //                                           ),
    //                               ),
    //                             )),
    //                       ],
    //                     ),
    //                   ),
    //                 ),
    //               ),
    //             ),
    //             // Nearby Section
    //             SliverToBoxAdapter(
    //               child: Obx(
    //                 () => Padding(
    //                   padding: const EdgeInsets.symmetric(horizontal: 12.0),
    //                   child: ListTile(
    //                     dense: true,
    //                     minLeadingWidth: 2,
    //                     contentPadding: EdgeInsets.symmetric(vertical: 0),
    //                     leading: Icon(
    //                       Icons.trending_up,
    //                       color: Theme.of(context).hintColor,
    //                     ),
    //                     title: Text(
    //                       controller.nearbyText.value,
    //                       style: TextStyle(
    //                           fontSize: 16, fontWeight: FontWeight.w500),
    //                     ),
    // trailing: InkWell(
    //   onTap: () {
    //     Get.toNamed(AppRoutes.kitchenList);
    //     // _openEndDrawer();
    //   },
    //   child: Padding(
    //     padding: const EdgeInsets.all(8.0),
    //     child: Container(
    //       padding: EdgeInsets.only(bottom: 1),
    //       decoration: BoxDecoration(
    //           border: Border(
    //               bottom: BorderSide(
    //         color: AppColors.primary,
    //         width: 1.0,
    //       ))),
    //       child: Text(
    //         "view_all".tr,
    //         style: TextStyle(
    //             fontWeight: FontWeight.w600,
    //             color: AppColors.primary,
    //             fontSize: 14),
    //       ),
    //     ),
    //   ),
    // ),
    //                   ),
    //                 ),
    //               ),
    //             ),
    //             // Popular Kitchens Grid
    //             // SliverPadding(
    //             //   padding:
    //             //       const EdgeInsets.symmetric(horizontal: 12.0), // <-- ADD THIS
    //             //   sliver: Obx(() => SliverGrid(
    //             //         gridDelegate:
    //             //             const SliverGridDelegateWithFixedCrossAxisCount(
    //             //           crossAxisCount: 2,
    //             //           crossAxisSpacing: 10,
    //             //           mainAxisSpacing: 10,
    //             //           childAspectRatio: 1.3,
    //             //         ),
    //             //         delegate: SliverChildBuilderDelegate(
    //             //           (context, index) {
    //             // if (controller.isLoading.value) {
    //             //   return GridShimmerEffect();
    //             // }
    //             // if (controller.popularKitchens.isEmpty) {
    //             //   return Center(
    //             //       child: Text('No popular kitchens available'));
    //             // }
    //             //             final kitchen = controller.popularKitchens[
    //             //                 index % controller.popularKitchens.length];

    //             //             return InkWell(
    //             //               onTap: () {
    //             //                 Get.toNamed(
    //             //                   AppRoutes.kitchenDetail,
    //             //                   arguments: {"kitchen_id": kitchen.id},
    //             //                 );
    //             //               },
    //             //               child: CustomGridContainer(
    //             //                 kitchenImg: kitchen.media.isNotEmpty
    //             //                     ? kitchen.media.first.url!
    //             //                     : "",
    //             //                 kitchenName: kitchen.name ?? "",
    //             //                 kitchenRatings: kitchen.rate ?? "",
    //             //                 kitchenDistance:
    //             //                     controller.calculateDisplayDistance(
    //             //                         kitchen.latitude!, kitchen.longitude!),
    //             //               ),
    //             //             );
    //             //           },
    //             //           childCount: controller.isLoading.value
    //             //               ? 6
    //             //               : controller.popularKitchens.length,
    //             //         ),
    //             //       )),
    //             // ),

    //             SliverPadding(
    //               padding: const EdgeInsets.symmetric(horizontal: 12.0),
    //               sliver: Obx(() => SliverGrid(
    //                     gridDelegate:
    //                         const SliverGridDelegateWithFixedCrossAxisCount(
    //                       crossAxisCount: 2,
    //                       crossAxisSpacing: 10,
    //                       mainAxisSpacing: 10,
    //                       childAspectRatio: 1.3,
    //                     ),
    //                     delegate: SliverChildBuilderDelegate(
    //                       (context, index) {
    //                         if (controller.isLoading.value) {
    //                           return GridShimmerEffect();
    //                         }
    //                         if (controller.popularKitchens.isEmpty) {
    //                           return Center(
    //                               child: Text('No popular kitchens available'));
    //                         }
    //                         final kitchen = controller.popularKitchens[index];
    //                         return _buildKitchenCard(kitchen, controller);
    //                       },
    //                       childCount: controller.isLoading.value
    //                           ? 4
    //                           : controller.popularKitchens.length > 4
    //                               ? 4
    //                               : controller.popularKitchens.length,
    //                     ),
    //                   )),
    //             ),
    //             SliverToBoxAdapter(
    //               child: Obx(() {
    //                 if (controller.isLoadingBanner.value ||
    //                     controller.banners.isEmpty) {
    //                   return Shimmer.fromColors(
    //                       child: Container(
    //                         height: 100,
    //                         width: double.infinity,
    //                         decoration: BoxDecoration(
    //                           color: Colors.grey,
    //                           borderRadius: BorderRadius.only(
    //                             topLeft: Radius.circular(12),
    //                             topRight: Radius.circular(12),
    //                           ),
    //                         ),
    //                       ),
    //                       baseColor: Colors.grey[300]!,
    //                       highlightColor: Colors.grey[100]!);
    //                 }

    //                 return ScaleInAnimation(
    //                   delay: const Duration(milliseconds: 400),
    //                   duration: const Duration(milliseconds: 500),
    //                   curve: Curves.easeOutCubic,
    //                   beginScale: 0.95,
    //                   child: Padding(
    //                     padding: const EdgeInsets.symmetric(
    //                         horizontal: 12, vertical: 10),
    //                     child: ClipRRect(
    //                       borderRadius: BorderRadius.circular(12),
    //                       child: CachedNetworkImage(
    //                         imageUrl: controller.banners.first,
    //                         height: 100,
    //                         width: double.infinity,
    //                         fit: BoxFit.cover,
    //                         placeholder: (context, url) => Container(
    //                             height: 140, color: Colors.grey.shade200),
    //                         errorWidget: (context, url, error) =>
    //                             Container(height: 140, color: Colors.grey),
    //                       ),
    //                     ),
    //                   ),
    //                 );
    //               }),
    //             ),
    //             SliverPadding(
    //               padding: const EdgeInsets.symmetric(horizontal: 12.0),
    //               sliver: Obx(() => SliverGrid(
    //                     gridDelegate:
    //                         const SliverGridDelegateWithFixedCrossAxisCount(
    //                       crossAxisCount: 2,
    //                       crossAxisSpacing: 10,
    //                       mainAxisSpacing: 10,
    //                       childAspectRatio: 1.3,
    //                     ),
    //                     delegate: SliverChildBuilderDelegate(
    //                       (context, index) {
    //                         if (controller.isLoading.value) {
    //                           return GridShimmerEffect();
    //                         }
    //                         final kitchen =
    //                             controller.popularKitchens[index + 4];
    //                         return _buildKitchenCard(kitchen, controller);
    //                       },
    //                       childCount: controller.isLoading.value
    //                           ? 0
    //                           : controller.popularKitchens.length > 4
    //                               ? controller.popularKitchens.length - 4
    //                               : 0,
    //                     ),
    //                   )),
    //             ),
    //           ],
    //         ),
    //         // Order Status Banner at bottom
    //         Obx(() {
    //           final orderStatusController = Get.find<OrderStatusController>();
    //           if (!orderStatusController.hasActiveOrders) {
    //             return const SizedBox.shrink();
    //           }

    //           final latestOrder = orderStatusController.latestOrder;
    //           if (latestOrder == null) {
    //             return const SizedBox.shrink();
    //           }

    //           final status = orderStatusController
    //               .getStatusNameById(latestOrder.orderStatusId);
    //           final statusText = status ?? 'Processing';

    //           // Don't show if status is "Cancel"
    //           if (statusText.toLowerCase() == 'cancel') {
    //             return const SizedBox.shrink();
    //           }

    //           return Positioned(
    //             bottom: 0,
    //             left: 0,
    //             right: 0,
    //             child: Card(
    //               child: Container(
    //                 alignment: Alignment.bottomCenter,
    //                 padding: const EdgeInsets.only(bottom: 5),
    //                 child: Container(
    //                   height: 55,
    //                   padding: const EdgeInsets.all(5),
    //                   margin: const EdgeInsets.only(left: 10, bottom: 5),
    //                   width: MediaQuery.of(context).size.width * 0.9,
    //                   decoration: BoxDecoration(
    //                     color: const Color.fromRGBO(237, 236, 237, 1),
    //                     borderRadius: BorderRadius.circular(10),
    //                   ),
    //                   child: Row(
    //                     children: [
    //                       const SizedBox(width: 10),
    //                       Expanded(
    //                         child: Text(
    //                           "Your order #${latestOrder.id} is $statusText",
    //                           style: GoogleFonts.poppins(
    //                             fontSize: 14,
    //                             fontWeight: FontWeight.w500,
    //                             color: AppColors.blackColor,
    //                           ),
    //                         ),
    //                       ),
    //                       Row(
    //                         mainAxisAlignment: MainAxisAlignment.end,
    //                         children: [
    //                           // View order button
    //                           IconButton(
    //                             onPressed: () async {
    //                               Get.toNamed(
    //                                 AppRoutes.orderDetail,
    //                                 parameters: {
    //                                   'orderId': latestOrder.id.toString(),
    //                                 },
    //                               );
    //                             },
    //                             icon: const Icon(
    //                               Icons.visibility,
    //                               size: 20,
    //                               color: Colors.redAccent,
    //                             ),
    //                           ),
    //                           // Close button
    //                           IconButton(
    //                             onPressed: () {
    //                               orderStatusController.closeOrder();
    //                             },
    //                             icon: const Icon(
    //                               Icons.close,
    //                               size: 20,
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //               ),
    //             ),
    //           );
    //         }),
    //       ],
    //     ),
    //   ),

    //   // )
    // );
  }

  // Widget _buildKitchenCard(dynamic kitchen, HomeController controller) {
  //   return HoverAnimation(
  //     onTap: () {
  //       Get.toNamed(
  //         AppRoutes.kitchenDetail,
  //         arguments: {"kitchen_id": kitchen.id},
  //       );
  //     },
  //     scaleAmount: 0.96,
  //     child: CustomGridContainer(
  //       kitchenImg: kitchen.media.isNotEmpty ? kitchen.media.first.url! : "",
  //       kitchenName: kitchen.name ?? "",
  //       kitchenRatings: kitchen.rate ?? "",
  // kitchenDistance: '',
  // kitchenDistanceFuture: controller.calculateDisplayDistance(
  //   kitchen.latitude!,
  //   kitchen.longitude!,
  //   kitchen.name ?? "",
  // ),
  //       heroTag: 'kitchen_image_${kitchen.id}',
  //     ),
  //   );
  // }
}

class FeatureItem {
  final String icon;
  final String title;

  const FeatureItem({
    required this.icon,
    required this.title,
  });
}
