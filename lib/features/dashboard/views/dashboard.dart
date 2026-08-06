import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../core/controllers/dashboard_controller.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../auth/views/login_screen.dart';
import '../../subscription/subscriptionType_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class CircularNotchedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final double notchRadius = 35.0; // Adjust to match FAB size and margin
    final double notchCenterX = size.width / 2;
    path.addOval(
        Rect.fromCircle(center: Offset(notchCenterX, 0), radius: notchRadius));
    path.fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find<DashboardController>();
    final bool hasRouteInitialIndex =
        Get.arguments != null && Get.arguments['initialIndex'] != null;
    final int routeInitialIndex = hasRouteInitialIndex
        ? Get.arguments['initialIndex'] as int
        : controller.initialIndex;

    // Keep the dashboard controller in sync when route arguments specify a starting tab.
    if (hasRouteInitialIndex) {
      controller.initialIndex = routeInitialIndex;
      controller.currentIndex.value = 1;
    }

    final int initialIndex = routeInitialIndex;
    debugPrint(
        '[BackDebug] build() called. defaultTargetPlatform=$defaultTargetPlatform');

    void triggerBack() {
      debugPrint('[BackDebug] triggerBack() called');
      controller.handleBackPress().then((shouldExit) {
        debugPrint(
            '[BackDebug] handleBackPress resolved, shouldExit=$shouldExit');
        if (shouldExit) {
          SystemNavigator.pop();
        }
      });
    }

    final double screenWidth = MediaQuery.of(context).size.width;
    final double iconSize =
        screenWidth * 0.07; // Responsive icon size based on screen width
    const double bottomBarHeight = 60.0; // Match BottomAppBar height

    final StorageService storageService = Get.find<StorageService>();
    final List<Widget> pages = [
      SubscriptionTypeScreen(), // index 0
      HomeScreen(
        initialIndex: initialIndex,
      ), // index 1 - Home (FAB center)
      CartScreen(), // index 2 - Cart (bottom right)
    ];

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          triggerBack();
        }
      },
      child: Stack(
        children: [
          Obx(() => Scaffold(
                extendBody: true, // Allow body to extend behind BottomAppBar
                body: pages[controller.currentIndex.value],
                // body: Obx(() => MediaQuery.removePadding(
                //       context: context,
                //       removeBottom: !controller.isBottomBarVisible.value,
                //       child: IndexedStack(
                //         index: controller.currentIndex.value,
                //         children:  [
                //           // MyOrderScreen(),
                //           SubscriptionTypeScreen(),
                //           HomeScreen(initialIndex: initialIndex,),
                //           CartScreen(),
                //         ],
                //       ),
                //     )),
                bottomNavigationBar: Obx(() => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: AppColors.background,
                      curve: Curves.easeInOut,
                      height: controller.isBottomBarVisible.value
                          ? bottomBarHeight
                          : 0,
                      child: AnimatedOpacity(
                        opacity:
                            controller.isBottomBarVisible.value ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: ClipPath(
                          clipper: CircularNotchedClipper(),
                          child: Container(
                            height: bottomBarHeight,
                            color: Colors.white,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                InkWell(
                                  onTap: () => controller.changeIndex(0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        "assets/img/calender_bottom2.png",
                                        height: iconSize,
                                        width: iconSize,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Subscription',
                                        style: TextStyle(
                                          fontSize: 10,
                                          height: 1.0,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                    width:
                                        56), // Space for the floating action button
                                InkWell(
                                  onTap: () => controller.changeIndex(2),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        "assets/img/cart.png",
                                        height: iconSize,
                                        width: iconSize,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'My Cart',
                                        style: TextStyle(
                                          fontSize: 10,
                                          height: 1.0,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )),
                floatingActionButton: Obx(() => AnimatedSlide(
                      offset: controller.isBottomBarVisible.value
                          ? Offset.zero
                          : const Offset(0, 2),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: AnimatedOpacity(
                        opacity:
                            controller.isBottomBarVisible.value ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: SizedBox(
                          width: 60.0,
                          height: 60.0,
                          child: FloatingActionButton(
                            onPressed: () => controller.changeIndex(1),
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            child: Container(
                              width: 80.0,
                              height: 80.0,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                      color: AppColors.primaryColororange,
                                      width: 1.5)
                                  //  color: Colors.amber,
                                  ),
                              child: Lottie.asset(
                                  'assets/animation/updated_home_tab.json',
                                  fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      ),
                    )),
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.centerDocked,
              )),
          if (defaultTargetPlatform == TargetPlatform.iOS)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 24,
              child: Builder(builder: (context) {
                double dragDistance = 0.0;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: (details) {
                    dragDistance = 0.0;
                    debugPrint(
                        '[BackDebug] edge strip: drag START at ${details.globalPosition}');
                  },
                  onHorizontalDragUpdate: (details) {
                    dragDistance += details.delta.dx;
                    debugPrint(
                        '[BackDebug] edge strip: drag UPDATE delta=${details.delta} total=$dragDistance');
                  },
                  onHorizontalDragEnd: (details) {
                    debugPrint(
                        '[BackDebug] edge strip: drag END velocity=${details.primaryVelocity} total=$dragDistance');
                    const double distanceThreshold = 60.0;
                    const double velocityThreshold = 150.0;
                    if (dragDistance > distanceThreshold ||
                        (details.primaryVelocity ?? 0) > velocityThreshold) {
                      triggerBack();
                    }
                  },
                );
              }),
            ),
        ],
      ),
    );
  }
}
