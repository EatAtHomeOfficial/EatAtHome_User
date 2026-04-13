import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../core/controllers/dashboard_controller.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../auth/views/login_screen.dart';
import '../../subscription/subscriptionType_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find<DashboardController>();
    final int initialIndex = controller.initialIndex;

    final AppColors appColors = Get.find();
    const double bottomBarHeight = 75.0; // Match BottomAppBar height

    final List<Widget> pages = [
      // if (controller.storageService.isLoggedIn())
      SubscriptionTypeScreen(), // index 0
      HomeScreen(
        initialIndex: initialIndex,
      ), // index 1
      CartScreen(), // index 2
    ];

    return WillPopScope(
      onWillPop: () async {
        return await controller.handleBackPress();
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
                    child: ClipRRect(
                      child: BottomAppBar(
                        shape: const CircularNotchedRectangle(),
                        notchMargin: 4.0,
                        height: bottomBarHeight,
                        color: Colors.white,
                        clipBehavior: Clip.antiAlias,
                        child: Container(
                          // color: Colors.amber,
                          // height: 100,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              InkWell(
                                onTap: () => controller.changeIndex(0),
                                child: Image.asset(
                                  "assets/img/calender_bottom2.png",
                                  scale: 0.6,
                                ),
                              ),
                              const SizedBox(
                                  width:
                                      56), // Increased from 48 for larger icons
                              InkWell(
                                onTap: () => controller.changeIndex(2),
                                child: Image.asset(
                                  "assets/img/cart.png",
                                  scale: 0.6,
                                  // height: 25, // Increased from 30
                                  // width: 25, // Increased from 30
                                ),
                              ),
                            ],
                          ),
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
