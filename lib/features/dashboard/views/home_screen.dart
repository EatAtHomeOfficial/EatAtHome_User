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
import '../widgets/exclusive_kitchens_section.dart';

import '../widgets/home_feature_widget.dart';
import '../widgets/home_location_widget.dart';
import '../widgets/home_title_text_area.dart';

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
                    ExclusiveKitchensSection(controller: controller),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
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
                              deliveryTimeLabel:
                                  controller.currentTabIndex.value == 0
                                      ? '60-70 mins'
                                      : controller.selectedDay.value == 'Today'
                                          ? '3 hrs'
                                          : 'Next day',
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
        ],
      ),
    );
  }
}

class FeatureItem {
  final String icon;
  final String title;

  const FeatureItem({
    required this.icon,
    required this.title,
  });
}
