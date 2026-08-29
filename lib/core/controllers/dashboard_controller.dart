import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import 'cart_controller.dart';
import 'home_controller.dart';
import 'subscription_controller.dart';

class DashboardController extends GetxController {
  var currentIndex = 1.obs; // Default to Home (center)
  var isBottomBarVisible = true.obs; // Track BottomAppBar visibility
  var initialIndex =
      Get.arguments != null && Get.arguments['initialIndex'] != null
          ? Get.arguments['initialIndex'] as int
          : 1;

  /// This stack maintains the bottom navigation history
  List<int> tabStack = [1]; // default first tab = Home,

  @override
  void onInit() {
    super.onInit();
    Logger()
        .i("DashboardController initialized with initialIndex: $initialIndex");
    // // Lazily register all controllers with tags
    // Only register if not already registered (to avoid conflicts with initial_bindings)
    if (!Get.isRegistered<SubscriptionController>(tag: 'subscription')) {
      Get.put<SubscriptionController>(SubscriptionController(),
          tag: 'subscription', permanent: true);
    }
    // Get.lazyPut<HomeController>(() => HomeController(), tag: 'home');
    if (!Get.isRegistered<CartController>(tag: 'cart')) {
      Get.lazyPut<CartController>(() => CartController(), tag: 'cart');
    }
    Logger().i(
        "DashboardController initialized with currentIndex: ${currentIndex.value}");

    // Initialize tab stack with current index (default is 1 = Home)
    tabStack = [currentIndex.value];
    Logger().i("Tab stack initialized: $tabStack");
  }

  void changeIndex(int index) {
    if (currentIndex.value == index) {
      // When already on home tab, still refresh home data
      if (index == 1) {
        try {
          final homeController = Get.find<HomeController>();
          homeController.fetchKitchens();
          homeController.fetchBanners();
        } catch (e) {
          Logger().e('HomeController not found: $e');
        }
      }
      return; // avoid duplicate push
    }
    currentIndex.value = index;
    if (index == 0 || index == 2) {
      isBottomBarVisible.value = true;
    }

    if (index == 2) {
      // Ensure CartController is initialized before accessing
      try {
        Get.find<CartController>(tag: 'cart').fetchCart();
      } catch (e) {
        Logger().e('CartController not found, initializing: $e');
        Get.put<CartController>(CartController(), tag: 'cart');
        Get.find<CartController>(tag: 'cart').fetchCart();
      }
    }

    if (index == 0) {
      // Ensure SubscriptionController is initialized before accessing
      try {
        Get.find<SubscriptionController>(tag: 'subscription')
            .fetchSubscriptionPlans();
        // else
        //   Get.toNamed(AppRoutes.login);
      } catch (e) {
        Logger().e('SubscriptionController not found, initializing: $e');
        Get.put<SubscriptionController>(SubscriptionController(),
            tag: 'subscription');
        Get.find<SubscriptionController>(tag: 'subscription')
            .fetchSubscriptionPlans();
      }
    }

    if (index == 1) {
      // Reload home data every time user opens the home tab
      try {
        final homeController = Get.find<HomeController>();
        homeController.fetchKitchens();
        homeController.fetchBanners();
      } catch (e) {
        Logger().e('HomeController not found when switching to home: $e');
      }
    }

    /// Add to stack only if different from last entry
    if (tabStack.last != index) {
      tabStack.add(index);
    }
  }

  void updateBottomBarVisibility(bool isVisible) {
    isBottomBarVisible.value = isVisible;
  }

  Future<bool> handleBackPress() async {
    Logger().i(
        "Back pressed. Current index: ${currentIndex.value}, Stack = $tabStack");

    /// Go back within tab history if more than one screen has been visited
    if (tabStack.length > 1) {
      tabStack.removeLast();
      int prev = tabStack.last;

      currentIndex.value = prev;

      Logger()
          .i("Popped tab stack. New current index: $prev, Stack = $tabStack");
      return false; // do NOT exit app
    }

    /// Stack exhausted (only the root tab remains) → show exit confirmation dialog
    Logger().i("Tab stack exhausted, showing exit confirmation dialog");
    _showExitConfirmationDialog();
    // Get.offNamed(AppRoutes.introduction);
    return false; // do NOT exit app
  }

  void _showExitConfirmationDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Exit App',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to exit the app?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'No',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFF9500),
                  Color(0xFFFFB84D),
                ],
              ),
            ),
            child: TextButton(
              onPressed: () {
                SystemNavigator.pop();
              },
              child: const Text(
                'Yes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
