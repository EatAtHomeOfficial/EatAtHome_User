import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../core/controllers/dashboard_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../subscription/subscriptionType_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';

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
    final int initialIndex = controller.initialIndex;

    final double screenWidth = MediaQuery.of(context).size.width;
    final double iconSize =
        screenWidth * 0.07; // Responsive icon size based on screen width
    const double bottomBarHeight = 60.0; // Match BottomAppBar height

    final List<Widget> pages = [
      // if (controller.storageService.isLoggedIn())
      SubscriptionTypeScreen(), // index 0
      HomeScreen(
        initialIndex: initialIndex,
      ), // index 1
      CartScreen(), // index 2
    ];

    return PopScope(
      canPop: false, // Prevents the app from closing immediately
      onPopInvoked: (didPop) async {
        if (didPop) {
          return;
        }
        await controller.handleBackPress();
      },
      child: Obx(() => Scaffold(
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
                  height:
                      controller.isBottomBarVisible.value ? bottomBarHeight : 0,
                  child: AnimatedOpacity(
                    opacity: controller.isBottomBarVisible.value ? 1.0 : 0.0,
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
                              child: Image.asset(
                                "assets/img/calender_bottom2.png",
                                height: iconSize,
                                width: iconSize,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(
                                width:
                                    56), // Space for the floating action button
                            InkWell(
                              onTap: () => controller.changeIndex(2),
                              child: Image.asset(
                                "assets/img/cart.png",
                                height: iconSize,
                                width: iconSize,
                                fit: BoxFit.contain,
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
                    opacity: controller.isBottomBarVisible.value ? 1.0 : 0.0,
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
    );
  }
}
