import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../core/controllers/dashboard_controller.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/controllers/order_status_controller.dart';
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

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  HomeScreen({Key? key, required this.initialIndex}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final DashboardController _dashboardController;
  late final ScrollController _scrollController;
  double _lastOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _dashboardController = Get.find<DashboardController>();
    _scrollController = ScrollController()..addListener(_handleScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Get.isRegistered<HomeController>()) {
        final controller = Get.find<HomeController>();
        if (controller.initialTab != widget.initialIndex) {
          controller.initialTab = widget.initialIndex;
          controller.setInitialIndex(widget.initialIndex);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (_dashboardController.currentIndex.value != 1) return;

    final currentOffset = _scrollController.offset;
    final scrollDelta = currentOffset - _lastOffset;
    if (scrollDelta.abs() <= 10) return;

    if (scrollDelta > 0 && currentOffset > 50) {
      _dashboardController.updateBottomBarVisibility(false);
    } else if (scrollDelta < 0 || currentOffset <= 50) {
      _dashboardController.updateBottomBarVisibility(true);
    }

    _lastOffset = currentOffset;
  }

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
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scaffoldKey.currentState?.openEndDrawer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    late HomeController controller;
    if (Get.isRegistered<HomeController>()) {
      controller = Get.find<HomeController>();
    } else {
      controller = Get.put(HomeController(initialTab: widget.initialIndex),
          permanent: true);
    }

    final OrderStatusController orderStatusController =
        Get.find<OrderStatusController>();
    final LocationService locationService = Get.find<LocationService>();

    // controller.changeTab(initialIndex);
    // Logger().i("current address in home screen : ${locationService.currentAddress.value}");

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const SideDrawer(),
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
                child: Image.asset(
              "assets/img/homescreen/home_backgroun.jpg",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            )),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                      child: RepaintBoundary(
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
                                    itemCount:
                                        controller.trendingKitchens.length,
                                    separatorBuilder: (_, __) => const Gap(10),
                                    itemBuilder: (_, index) {
                                      final item =
                                          controller.trendingKitchens[index];

                                      return FoodItemCard(
                                        kitchen: item,
                                        kitchenDistanceFuture:
                                            controller.calculateDisplayDistance(
                                          item.restaurant!.latitude!,
                                          item.restaurant!.longitude!,
                                          item.restaurant!.name ?? '',
                                        ),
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
                      Obx(
                        () => controller.currentTabIndex.value == 0
                            ? ExclusiveKitchensSection(controller: controller)
                            : const SizedBox.shrink(),
                      ),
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
                    ],
                  ))),
                  Obx(
                    () {
                      if (controller.isLoading.value) {
                        return SliverList.separated(
                          itemCount: 4,
                          separatorBuilder: (_, __) => const Gap(18),
                          itemBuilder: (_, __) {
                            return const KitchenCardShimmer();
                          },
                        );
                      }

                      if (controller.popularKitchens.isEmpty) {
                        return SliverToBoxAdapter(
                            child: Center(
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
                        ));
                      }

                      final kitchens = controller.popularKitchens.toList();
                      final deliveryTimeLabel =
                          controller.currentTabIndex.value == 0
                              ? '3 hrs'
                              : controller.selectedDay.value == 'Today'
                                  ? '3 hrs'
                                  : 'Next day';
                      return SliverPadding(
                          padding: const EdgeInsets.only(top: 10),
                          sliver: SliverList.separated(
                            itemCount: kitchens.length,
                            separatorBuilder: (_, __) => const Gap(18),
                            itemBuilder: (_, index) {
                              final restaurant = kitchens[index];

                              return KitchenFoodCard(
                                restaurant: restaurant,
                                deliveryTimeLabel: deliveryTimeLabel,
                                kitchenDistanceFuture:
                                    controller.calculateDisplayDistance(
                                  restaurant.latitude!,
                                  restaurant.longitude!,
                                  restaurant.name ?? '',
                                ),
                              );
                            },
                          ));
                    },
                  ),
                  Obx(
                    () => SliverToBoxAdapter(
                        child: SizedBox(
                      height: _shouldShowOrderStatus(orderStatusController)
                          ? 108
                          : 20,
                    )),
                  ),
                ],
              ),
            ),
          ),
          Obx(
            () => Positioned(
              left: 16,
              right: 16,
              bottom: _dashboardController.isBottomBarVisible.value ? 60 : 0,
              child: SafeArea(
                top: false,
                child: Obx(() {
                  if (!_shouldShowOrderStatus(orderStatusController)) {
                    return const SizedBox.shrink();
                  }

                  final order = orderStatusController.latestOrder!;
                  final status = orderStatusController
                          .getStatusNameById(order.orderStatusId) ??
                      'Processing';

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Get.toNamed(
                        AppRoutes.orderDetail,
                        parameters: {'orderId': order.id.toString()},
                      ),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFCF7),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF4E9DD)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1ABB7733),
                              blurRadius: 16,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E5),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: Color(0xFFFF5900),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Order #${order.id}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF343D50),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    status,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFFFF5900),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: Color(0xFF969AA4),
                            ),
                            IconButton(
                              tooltip: 'Dismiss order status',
                              visualDensity: VisualDensity.compact,
                              onPressed: orderStatusController.closeOrder,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 19,
                                color: Color(0xFF969AA4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _shouldShowOrderStatus(OrderStatusController controller) {
    if (!controller.hasActiveOrders) return false;

    final order = controller.latestOrder;
    if (order == null) return false;

    final status =
        controller.getStatusNameById(order.orderStatusId)?.trim().toLowerCase();
    return status != 'cancel' && status != 'cancelled';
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
