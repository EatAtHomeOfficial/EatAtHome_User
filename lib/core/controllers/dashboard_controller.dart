import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';

import '../utils/app_exit.dart';
import '../data/services/storage_service.dart';
import '../utils/notification_helper.dart';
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
  String? _cartReturnRoute;
  Map<String, dynamic>? _cartReturnArguments;
  List<int>? _cartReturnTabStack;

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
    if (index != 2) {
      clearCartReturnTarget();
    }

    if (index == 2 && !Get.find<StorageService>().isLoggedIn()) {
      NotificationHelper.showLoginRequired();
      return;
    }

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

  void setCartReturnTarget({
    required String route,
    required Map<String, dynamic> arguments,
  }) {
    _cartReturnRoute = route;
    _cartReturnArguments = Map<String, dynamic>.from(arguments);
    _cartReturnTabStack = List<int>.from(tabStack);
  }

  void clearCartReturnTarget() {
    _cartReturnRoute = null;
    _cartReturnArguments = null;
    _cartReturnTabStack = null;
  }

  void updateBottomBarVisibility(bool isVisible) {
    isBottomBarVisible.value = isVisible;
  }

  Future<bool> handleBackPress() async {
    Logger().i(
        "Back pressed. Current index: ${currentIndex.value}, Stack = $tabStack");

    if (currentIndex.value == 2 && _cartReturnRoute != null) {
      final route = _cartReturnRoute!;
      final arguments = _cartReturnArguments;
      final previousTabStack = _cartReturnTabStack;
      clearCartReturnTarget();

      tabStack = previousTabStack?.isNotEmpty == true
          ? List<int>.from(previousTabStack!)
          : [1];
      currentIndex.value = tabStack.last;
      Get.toNamed(route, arguments: arguments);
      return false;
    }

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
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF4E9DD)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1ABB7733),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E5),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.exit_to_app_rounded,
                  color: Color(0xFFFF5900),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Exit app?',
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 22,
                  color: const Color(0xFF2B2118),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to leave Home Food India?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF77716B),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: Get.back,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF343D50),
                        side: const BorderSide(color: Color(0xFFE9DED2)),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Stay',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFF650B),
                            Color(0xFFFF9C1A),
                          ],
                        ),
                      ),
                      child: TextButton(
                        onPressed: () async {
                          Get.back();
                          await AppExit.close();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Exit',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
