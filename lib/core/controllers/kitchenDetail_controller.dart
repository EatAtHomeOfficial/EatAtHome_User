import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

import '../data/models/couponList_model.dart' show Datum;
import '../data/models/kitchen_detailBy_category.dart';
import '../data/models/kitchen_detail_model.dart';

import '../data/services/api_service.dart';
import '../../features/kitchen/widget/coupon_result_dialog.dart';
import '../data/services/location_service.dart';
import '../data/services/storage_service.dart';
import '../routes/app_router.dart';
import '../utils/constants/app_color_constants.dart';
import 'dashboard_controller.dart';
import 'home_controller.dart';
import '../utils/notification_helper.dart';

class KitchenController extends GetxController
    with GetTickerProviderStateMixin {
  TabController? tabController;
  VoidCallback? _tabControllerListener;
  var isVeg = true.obs;
  var selectedTabIndex = 0.obs;
  var activeCategoryId = ''.obs;
  var kitchen = Rxn<KitchenDetail>();
  var tabDataList = <Map<String, String>>[].obs;
  var foodsByCategory = <String, List<The9>>{}.obs;
  var quantities = <int, int>{}.obs; // foodId : quantity
  var favorites = <int, bool>{}.obs; // foodId : isFavorite
  var isLoading = <String, bool>{}.obs; // categoryId : isLoading
  // CHANGE: Added isKitchenLoading to track kitchen details fetch
  var isKitchenLoading = true.obs;
  var isKitchenFavorite = false.obs;
  final ApiService apiService = Get.find<ApiService>();
  final HomeController _homeController = Get.find<HomeController>();
  final LocationService _locationService = Get.find<LocationService>();
  // caches for distance computations similar to HomeController
  final Map<String, double> _distanceValueCache = {};
  // track in-flight requests to avoid duplicates
  final Map<String, Future<double>> _inFlightRequests = {};
  String? _lastUserLocationKey; // used to invalidate cache when origin moves
  final StorageService storageService = Get.find<StorageService>();
  var totalItems = 0.obs;
  // CHANGE: Added isAddingToCart for loading state
  var isAddingToCart = false.obs;

  RxInt order_preorder = 0.obs;

  final Map<String, Map<String, String>> categoryMap = {
    '8': {'name': 'Breakfast', 'timing': '07:15-11:00'},
    '9': {'name': 'Lunch', 'timing': '11:30-16:00'},
    '7': {'name': 'Snacks', 'timing': '16:00-19:00'},
    '10': {'name': 'Dinner', 'timing': '18:30-22:00'},
    '12': {'name': 'Curries & Sides', 'timing': '11:30-20:30'},
  };

  var coupons = <Datum>[].obs;
  var isApplyingCoupon = false.obs;
  var appliedCoupon = Rxn<Datum>();
  var showGoToCart = false.obs;
  var addedItemsCount =
      0.obs; // Store count of items successfully added to cart
  var isOutsideDeliveryRange = false.obs;
  var _hasShownDeliveryRangePopup = false;
  var isCurriesAndSidesSelected = false.obs; // Track if category 12 is selected
  final String curriesAndSidesCategoryId =
      '12'; // Category ID for Curries & Sides

  final isfromlist = Get.arguments?['isfromlist'] ?? false;

  // Get dynamic timing for Curries & Sides based on selected day
  String getCurriesAndSidesTiming() {
    final isPreOrder = _homeController.currentTabIndex.value == 1;
    if (isPreOrder) {
      final selectedDay = _homeController.selectedDay.value;
      if (selectedDay == 'Today') {
        return '11:30 - 19:30'; // 7:30 PM
      } else {
        return '11:30 - 20:30'; // 8:30 PM
      }
    }
    return '11:30 - 20:30'; // Default timing
  }

  // Check if current time is after 7:30 PM (19:30) for Today
  bool isAfterCurriesAndSidesEndTime() {
    final isPreOrder = _homeController.currentTabIndex.value == 1;
    if (!isPreOrder) return false;

    final selectedDay = _homeController.selectedDay.value;
    if (selectedDay != 'Today') return false;

    final now = TimeOfDay.now();
    // Check if current time is after 7:30 PM (19:30)
    return now.hour > 19 || (now.hour == 19 && now.minute >= 30);
  }

  bool get shouldShowDeliveryRangePopup {
    return isOutsideDeliveryRange.value && !_hasShownDeliveryRangePopup;
  }

  void markDeliveryRangePopupShown() {
    _hasShownDeliveryRangePopup = true;
  }

  // Method to select Curries & Sides category
  Future<void> selectCurriesAndSides() async {
    // Check if it's preorder mode with "Today" selected and time is after 7:30 PM
    if (isAfterCurriesAndSidesEndTime()) {
      // Show popup and return without selecting
      await _showCurriesAndSidesTimeRestrictionDialog();
      return;
    }

    isCurriesAndSidesSelected.value = true;
    activeCategoryId.value = curriesAndSidesCategoryId;
    // Load foods for category 12 if not already loaded
    if (!foodsByCategory.containsKey(curriesAndSidesCategoryId) ||
        isLoading[curriesAndSidesCategoryId] != true) {
      await loadFoods(curriesAndSidesCategoryId, forceRefresh: true);
    }
    Logger().i('Curries & Sides (category 12) selected');
  }

  // Show dialog when Curries & Sides is clicked after 7:30 PM on Today
  Future<void> _showCurriesAndSidesTimeRestrictionDialog() async {
    await Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.splashBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Text(
          "Curries & Sides unavailable".tr,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColororange,
          ),
        ),
        content: Text(
          "Curries & Sides are only available until 7:30 PM for today's orders. Please select tomorrow to order Curries & Sides."
              .tr,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.greyColor,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColororange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'OK'.tr,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // Method to deselect Curries & Sides and return to normal tab selection
  Future<void> deselectCurriesAndSides() async {
    isCurriesAndSidesSelected.value = false;

    if (tabDataList.isNotEmpty && selectedTabIndex.value < tabDataList.length) {
      final categoryId = tabDataList[selectedTabIndex.value]['categoryId']!;
      activeCategoryId.value = categoryId;
      if (!foodsByCategory.containsKey(categoryId) ||
          isLoading[categoryId] != true) {
        await loadFoods(categoryId, forceRefresh: true);
      }
      Logger().i('Curries & Sides deselected, keeping category: $categoryId');
    } else {
      Logger().i('Curries & Sides deselected, returning to normal tabs');
    }
  }

  Worker? _quantityWorker;

  @override
  void onInit() {
    super.onInit();
    final int kitchenId =
        Get.arguments?['kitchen_id'] ?? 293; // Default to 293 if not provided
    fetchKitchenDetails(kitchenId).then((_) => loadCoupons(kitchenId));
    _quantityWorker = ever(quantities, (_) {
      totalItems.value = quantities.values.fold(0, (sum, qty) => sum + qty);
    });
  }

  Future<void> loadCoupons(int kitchenId) async {
    // final list = await Get.find<ApiService>().getCoupons(kitchenId);
    final list = await apiService.getCoupons(kitchenId);
    coupons.assignAll(list);
  }

  Future<void> applyCouponCode(Datum coupon) async {
    if (isApplyingCoupon.value) return;

    isApplyingCoupon.value = true;
    appliedCoupon.value = coupon;

    bool success = false;
    String message = 'Unable to apply this coupon. Please try again.';
    try {
      final result = await apiService.applyCoupon(
        kitchenId: Get.arguments?['kitchen_id'] ?? 293,
        couponCode: coupon.code!,
      );
      success = result['success'] == true;
      final apiMessage = result['message']?.toString().trim();
      if (apiMessage != null && apiMessage.isNotEmpty) {
        message = apiMessage;
      } else if (success) {
        message = 'Coupon ${coupon.code} applied successfully!';
      }
    } catch (error) {
      Logger().e('Failed to apply coupon: $error');
    } finally {
      if (!success) appliedCoupon.value = null;
      appliedCoupon.refresh();
      isApplyingCoupon.value = false;
    }

    if (isClosed) return;
    await Get.dialog<void>(
      CouponResultDialog(
        success: success,
        message: message,
        minimumOrder: coupon.minOrder,
      ),
      barrierColor: Colors.black54,
    );
  }

  Future<void> fetchKitchenDetails(int kitchenId) async {
    final myLat = _locationService.currentPosition.value?.latitude ?? 13.084955;
    final myLon =
        _locationService.currentPosition.value?.longitude ?? 80.2101333;

    final areaLat = _homeController.selectedAddress.value?['latitude'] ?? myLat;
    final areaLon =
        _homeController.selectedAddress.value?['longitude'] ?? myLon;

    final enjoy = _homeController.currentTabIndex.value == 0 ? 1 : 2;
    order_preorder.value = enjoy;
    try {
      // CHANGE: Set isKitchenLoading to true before fetching
      isKitchenLoading.value = true;
      kitchen.value = await apiService.getKitchenDetails(
          myLat: myLat,
          myLon: myLon,
          areaLat: areaLat,
          areaLon: areaLon,
          enjoy: enjoy,
          kitchenId: kitchenId);
      if (kitchen.value != null) {
        await processCategories();
        // Check if kitchen is within delivery range
        await checkDeliveryRange();
      }
    } catch (e) {
      NotificationHelper.show('Error', 'Failed to load kitchen details');
      Logger().e(e.toString());
    } finally {
      // CHANGE: Set isKitchenLoading to false after fetch completes
      isKitchenLoading.value = false;
    }
  }

  /// Determine whether the kitchen is outside delivery range by
  /// computing the current distance.  This method now uses the same
  /// matrix/caching logic as the home controller and is asynchronous.
  Future<void> checkDeliveryRange() async {
    if (kitchen.value?.data == null) return;

    final kitchenLat = kitchen.value!.data!.latitude;
    final kitchenLon = kitchen.value!.data!.longitude;

    if (kitchenLat == null || kitchenLon == null) {
      isOutsideDeliveryRange.value = false;
      return;
    }

    try {
      double restaurantLat = double.parse(kitchenLat);
      double restaurantLng = double.parse(kitchenLon);

      double userLat;
      double userLng;
      if (_homeController.selectedAddress.value != null &&
          _homeController.selectedAddress.value!['latitude'] != null &&
          _homeController.selectedAddress.value!['longitude'] != null) {
        userLat = _homeController.selectedAddress.value!['latitude'] is double
            ? _homeController.selectedAddress.value!['latitude'] as double
            : double.parse(
                _homeController.selectedAddress.value!['latitude'].toString());
        userLng = _homeController.selectedAddress.value!['longitude'] is double
            ? _homeController.selectedAddress.value!['longitude'] as double
            : double.parse(
                _homeController.selectedAddress.value!['longitude'].toString());
      } else {
        userLat = _locationService.currentPosition.value?.latitude ?? 13.084955;
        userLng =
            _locationService.currentPosition.value?.longitude ?? 80.2101333;
      }

      // Clear caches if user location changed
      final userLocationKey =
          '${userLat.toStringAsFixed(4)},${userLng.toStringAsFixed(4)}';
      if (_lastUserLocationKey != null &&
          _lastUserLocationKey != userLocationKey) {
        _distanceValueCache.clear();
        _inFlightRequests.clear();
        Logger().i(
            'User location changed in kitchen detail, cleared all distance caches');
      }
      _lastUserLocationKey = userLocationKey;

      // try to get numeric distance from cache/matrix
      double distance =
          await _getDistance(userLat, userLng, restaurantLat, restaurantLng);

      isOutsideDeliveryRange.value = distance > 10.0;
      _hasShownDeliveryRangePopup = false;
      Logger().i(
          'Kitchen distance: ${distance.toStringAsFixed(2)} km, Outside range: ${isOutsideDeliveryRange.value}');
    } catch (e) {
      Logger().e('Error checking delivery range: $e');
      isOutsideDeliveryRange.value = false;
    }
  }

  // synchronous fallback using geolocator
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // km
  }

  /// Shared helper for matrix/cached distance with deduplication.
  /// If multiple callers request the same origin/destination pair before the first
  /// completes, they share the same Future to avoid duplicate API calls.
  Future<double> _getDistance(double userLat, double userLng,
      double restaurantLat, double restaurantLng) async {
    // Normalize cache key with consistent precision
    final cacheKey =
        '${userLat.toStringAsFixed(4)},${userLng.toStringAsFixed(4)}:${restaurantLat.toStringAsFixed(4)},${restaurantLng.toStringAsFixed(4)}';

    // Check numeric cache first
    if (_distanceValueCache.containsKey(cacheKey)) {
      return _distanceValueCache[cacheKey]!;
    }

    // Check if request is already in flight
    if (_inFlightRequests.containsKey(cacheKey)) {
      Logger().i('Reusing in-flight request for kitchen detail distance');
      return _inFlightRequests[cacheKey]!;
    }

    // Create and track future
    final future = () async {
      double dist = -1;
      try {
        dist = await apiService.getDistanceFromMatrix(
            userLat, userLng, restaurantLat, restaurantLng);
        Logger().i('Distance Matrix returned: ${dist} km');
      } catch (e) {
        Logger().e('Matrix call failed: $e');
      }
      if (dist < 0) {
        dist =
            calculateDistance(userLat, userLng, restaurantLat, restaurantLng);
        Logger().i('Using geolocator fallback: ${dist.toStringAsFixed(2)} km');
      }
      return dist;
    }();

    _inFlightRequests[cacheKey] = future;

    try {
      final dist = await future;
      _distanceValueCache[cacheKey] = dist;

      // Limit cache size
      if (_distanceValueCache.length > 100) {
        final keysToRemove = _distanceValueCache.keys
            .take(_distanceValueCache.length - 100)
            .toList();
        for (var key in keysToRemove) {
          _distanceValueCache.remove(key);
        }
      }

      return dist;
    } finally {
      _inFlightRequests.remove(cacheKey);
    }
  }

  Future<void> processCategories() async {
    var categoryFormat = kitchen.value!.data!.categoryFormat;
    categoryFormat
        .sort((a, b) => int.parse(a.priority!) - int.parse(b.priority!));

    List<Map<String, String>> tabData = [];
    for (var cat in categoryFormat) {
      if (cat.isAvailable == '1') {
        var id = cat.categoryId!;
        var info = categoryMap[id];
        if (info != null) {
          tabData.add({
            'name': info['name']!,
            'timing': info['timing']!,
            'categoryId': id,
          });
        }
      }
    }

    tabDataList.value = tabData;

    // Guard: Return early if no categories are available
    if (tabDataList.isEmpty) {
      Logger().w('No available categories found for this kitchen');
      return;
    }

    // Dispose existing tabController if it exists
    if (tabController != null) {
      try {
        if (_tabControllerListener != null) {
          tabController!.removeListener(_tabControllerListener!);
        }
        tabController!.dispose();
      } catch (e) {
        Logger().e('Error disposing tabController: $e');
      }
      tabController = null;
      _tabControllerListener = null;
    }

    // Wait a frame to ensure previous controller is fully disposed
    await Future.delayed(const Duration(milliseconds: 50));

    tabController = TabController(length: tabDataList.length, vsync: this);
    _tabControllerListener = () async {
      if (!tabController!.indexIsChanging &&
          selectedTabIndex.value != tabController!.index) {
        final newIndex = tabController!.index;

        if (newIndex < 0 || newIndex >= tabDataList.length) {
          return;
        }

        if (isCurriesAndSidesSelected.value) {
          isCurriesAndSidesSelected.value = false;
        }

        selectedTabIndex.value = newIndex;
        final categoryId = tabDataList[newIndex]['categoryId']!;
        activeCategoryId.value = categoryId;
        await loadFoods(
          categoryId,
          forceRefresh: true,
        );
      }
    };
    tabController!.addListener(_tabControllerListener!);

    // int initialIndex = determineInitialTab();
    // selectedTabIndex.value = initialIndex;
    // tabController?.animateTo(initialIndex);
    // loadFoods(tabDataList[initialIndex]['categoryId']!, forceRefresh: true);
    int initialIndex = determineInitialTab();
    selectedTabIndex.value = initialIndex;
    tabController?.animateTo(initialIndex);

    final initialCategory = tabDataList[initialIndex]['categoryId']!;
    activeCategoryId.value = initialCategory;

    /// Load current category
    await loadFoods(
      initialCategory,
      forceRefresh: true,
    );

    /// NEW
    /// preload Curries & Sides
    if (initialCategory != curriesAndSidesCategoryId) {
      loadFoods(
        curriesAndSidesCategoryId,
        forceRefresh: true,
      );
    }
  }

  int determineInitialTab() {
    TimeOfDay now = TimeOfDay.now();
    int initialIndex = 0;
    for (int i = 0; i < tabDataList.length; i++) {
      var timing = tabDataList[i]['timing']!;
      var parts = timing.split('-');
      var start = parseTime(parts[0]);
      var end = parseTime(parts[1]);
      if (now.isAfter(start) && now.isBefore(end)) {
        initialIndex = i;
        break;
      } else if (now.isAfter(end)) {
        initialIndex = i + 1;
      }
    }
    if (initialIndex >= tabDataList.length) initialIndex = 0;
    return initialIndex;
  }

  TimeOfDay parseTime(String timeStr) {
    var parts = timeStr.trim().split(':');
    return TimeOfDay(
      hour: int.parse(parts[0].trim()),
      minute: int.parse(parts[1].trim()),
    );
  }

  Future<void> loadFoods(String categoryId, {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        foodsByCategory.containsKey(categoryId) &&
        isLoading[categoryId] != true) return;

    try {
      isLoading[categoryId] = true;
      isLoading.refresh();
      final enjoy = _homeController.currentTabIndex.value == 0 ? 1 : 2;
      final int kitchenId = Get.arguments['kitchen_id'] ?? 293;
      final kitchenDetailFromCategory = await apiService.getFoodsByCategory(
          kitchenId, categoryId, 'all', enjoy);
      if (kitchenDetailFromCategory != null &&
          kitchenDetailFromCategory.data != null) {
        foodsByCategory[categoryId] = kitchenDetailFromCategory.data!.foods;
      } else {
        foodsByCategory[categoryId] = [];
      }
    } catch (e) {
      NotificationHelper.show(
          'Error', 'Failed to load foods for category $categoryId');
      Logger()
          .e('Error fetching foods for category $categoryId: ${e.toString()}');
      foodsByCategory[categoryId] = [];
    } finally {
      isLoading[categoryId] = false;
      isLoading.refresh();
      foodsByCategory.refresh();
    }
  }

  Future<void> toggleVegNonVeg(bool value) async {
    isVeg.value = value;
    foodsByCategory.clear();
    isLoading.clear();

    final categoryId = isCurriesAndSidesSelected.value
        ? curriesAndSidesCategoryId
        : (tabDataList.isNotEmpty && selectedTabIndex.value < tabDataList.length
            ? tabDataList[selectedTabIndex.value]['categoryId']!
            : curriesAndSidesCategoryId);

    activeCategoryId.value = categoryId;

    if (categoryId != curriesAndSidesCategoryId) {
      await Future.wait([
        loadFoods(categoryId, forceRefresh: true),
        loadFoods(curriesAndSidesCategoryId, forceRefresh: true),
      ]);
      Logger().i(
          'Veg mode: $value, fetching category: $categoryId and Curries & Sides (category 12)');
    } else {
      await loadFoods(curriesAndSidesCategoryId, forceRefresh: true);
      Logger().i('Veg mode: $value, fetching Curries & Sides (category 12)');
    }
  }

  List<The9> getFilteredItems(int tabIndex) {
    final categoryId = activeCategoryId.value.isNotEmpty
        ? activeCategoryId.value
        : (isCurriesAndSidesSelected.value
            ? curriesAndSidesCategoryId
            : tabDataList[tabIndex]['categoryId']!);

    return foodsByCategory[categoryId] ?? [];
  }

  // CHANGE: Added method to check if current time is within tab's time slot
  bool isTabActive(String timing) {
    TimeOfDay now = TimeOfDay.now();
    var parts = timing.split('-');
    var start = parseTime(parts[0]);
    var end = parseTime(parts[1]);
    return now.isAfter(start) && now.isBefore(end);
  }

  // Check if a slot has passed for today (end time has passed)
  bool hasSlotPassedForToday(String timing) {
    TimeOfDay now = TimeOfDay.now();
    var parts = timing.split('-');
    var end = parseTime(parts[1]);
    // Check if current time is after the end time (slot has completed)
    return now.isAfter(end);
  }

  // Check if a slot is currently active (between start and end time)
  bool isSlotCurrentlyActive(String timing) {
    TimeOfDay now = TimeOfDay.now();
    var parts = timing.split('-');
    var start = parseTime(parts[0]);
    var end = parseTime(parts[1]);
    // Check if current time is between start and end
    return now.isAfter(start) && now.isBefore(end);
  }

  // Check if a slot is in the future (start time hasn't arrived yet)
  bool isSlotInFuture(String timing) {
    TimeOfDay now = TimeOfDay.now();
    var parts = timing.split('-');
    var start = parseTime(parts[0]);
    // Check if current time is before the start time
    return now.isBefore(start);
  }

  bool hasEnoughTimeForOrderNow(String timing) {
    final endTime = parseTime(timing.split('-').last);
    final now = DateTime.now();
    final slotEnd =
        DateTime(now.year, now.month, now.day, endTime.hour, endTime.minute);
    return slotEnd.difference(now) > const Duration(hours: 3);
  }

  Future<void> updateQuantity(
      int foodId, bool increase, String categoryId) async {
    // Disable quantity updates if outside delivery range
    if (isOutsideDeliveryRange.value) {
      return;
    }

    if (!increase) {
      quantities[foodId] = (quantities[foodId] ?? 0) - 1;
      if (quantities[foodId]! <= 0) quantities.remove(foodId);
      quantities.refresh();
      Logger()
          .i('Quantity updated for foodId $foodId: ${quantities[foodId] ?? 0}');
      return;
    }

    // Handle Curries & Sides (category 12) which may not be in tabDataList
    Map<String, String>? tab;
    if (categoryId == curriesAndSidesCategoryId) {
      // Create a default tab entry for Curries & Sides
      final timing = getCurriesAndSidesTiming();
      tab = {
        'name': 'Curries & Sides',
        'timing': timing,
        'categoryId': curriesAndSidesCategoryId,
      };
    } else {
      // Look up in tabDataList for regular categories
      tab = tabDataList
          .firstWhereOrNull((tab) => tab['categoryId'] == categoryId);
    }

    if (tab == null) {
      NotificationHelper.show('Error', 'Category not found');
      Logger().e('Category not found: $categoryId');
      return;
    }

    // Skip timing restrictions for 3+ Hrs tab (currentTabIndex == 1)
    // Timing restrictions only apply to 60 mins delivery (currentTabIndex == 0)
    final isPreOrderTab = _homeController.currentTabIndex.value == 1;

    // Check if we're in preorder mode with "Today" selected
    if (isPreOrderTab && _homeController.selectedDay.value == 'Today') {
      final timing = tab['timing']!;
      final tabName = tab['name']!;

      // Only allow future slots (start time hasn't arrived yet) for "Today"
      // If slot has started (current or past), show popup
      if (!isSlotInFuture(timing)) {
        // This slot is either currently active or has passed, show popup
        final shouldSwitch = await _showSlotCompletedDialog(tabName, timing);
        if (shouldSwitch == true) {
          // Change to Tomorrow and reload
          _homeController.changeDay('Tomorrow');
          final int kitchenId = Get.arguments['kitchen_id'] ?? 293;
          await fetchKitchenDetails(kitchenId);
          return;
        } else {
          // User cancelled, don't add item
          return;
        }
      }
    }

    if (!isPreOrderTab) {
      // Order Now needs three hours to complete delivery before the slot ends.
      final timing = tab['timing']!;
      final tabName = tab['name']!;

      if (!hasEnoughTimeForOrderNow(timing)) {
        final shouldSwitch = await _showSlotCompletedDialog(
          tabName,
          timing,
          fromOrderNow: true,
        );
        if (shouldSwitch == true) {
          final int kitchenId = Get.arguments['kitchen_id'] ?? 293;
          await _switchToPreorderTomorrow(kitchenId);
        }
        return;
      }
    }

    // Reset showGoToCart and addedItemsCount when user starts selecting items again
    if (showGoToCart.value) {
      showGoToCart.value = false;
      addedItemsCount.value = 0;
    }

    quantities[foodId] = (quantities[foodId] ?? 0) + 1;
    quantities.refresh();
    Logger().i('Quantity updated for foodId $foodId: ${quantities[foodId]}');
  }

  // Show dialog when today's slot is completed
  Future<bool?> _showSlotCompletedDialog(
    String tabName,
    String timing, {
    bool fromOrderNow = false,
  }) async {
    var parts = timing.split('-');

    return await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.splashBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Text(
          fromOrderNow
              ? "No Order Now slots available".tr
              : "Today's slot is completed".tr,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColororange,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fromOrderNow
                  ? "The $tabName slot cannot be delivered within the 3-hour Order Now window today. Please switch to preorder for tomorrow."
                      .tr
                  : "The $tabName slot (${parts[0]}-${parts[1]}) has already started or completed for today. Please order for tomorrow."
                      .tr,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.greyColor,
              ),
            ),
            const Gap(8),
            Text(
              fromOrderNow
                  ? "Switch to preorder for tomorrow to continue.".tr
                  : "Only future slots are available for today's orders.".tr,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.greyColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false), // Cancel
            child: Text(
              'Cancel'.tr,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.greyColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true), // OK - switch to tomorrow
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColororange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              fromOrderNow ? 'Switch to Tomorrow'.tr : 'OK'.tr,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _switchToPreorderTomorrow(int kitchenId) async {
    _homeController.selectedDay.value = 'Tomorrow';
    _homeController.changeTab(1);
    await fetchKitchenDetails(kitchenId);
  }

  Future<void> navigateToCart() async {
    final dashboardController = Get.find<DashboardController>();

    if (Get.currentRoute == AppRoutes.kitchenDetail) {
      final routeArguments = Get.arguments;
      dashboardController.setCartReturnTarget(
        route: AppRoutes.kitchenDetail,
        arguments: routeArguments is Map
            ? Map<String, dynamic>.from(routeArguments)
            : <String, dynamic>{},
      );
    } else {
      dashboardController.clearCartReturnTarget();
    }

    // Ensure we return to the dashboard screen (if we're on a pushed detail route)
    // before switching to the cart tab.
    if (Get.currentRoute != AppRoutes.dashboard) {
      Get.until((route) => route.settings.name == AppRoutes.dashboard);
    }

    dashboardController.changeIndex(2);
  }

  /// Adds all selected items to the cart.
  ///
  /// Returns `true` if every item was successfully added. The caller can
  /// react (e.g. navigate to cart) only on success.
  Future<bool> addToCart() async {
    if (!storageService.isLoggedIn()) {
      NotificationHelper.showLoginRequired();
      return false;
    }

    if (quantities.isEmpty) {
      NotificationHelper.show('Error', 'Cart is empty');
      return false;
    }

    isAddingToCart.value = true;
    final enjoy = _homeController.currentTabIndex.value == 0 ? 1 : 2;
    final dayDuration = _homeController.currentTabIndex.value == 1
        ? (_homeController.selectedDay.value == 'Today' ? 1 : 2)
        : null;
    final int kitchenId = Get.arguments['kitchen_id'] ?? 293;
    final String? currentKitchenId = storageService.getCurrentKitchenId();
    int addedItems = 0;
    List<int> failedFoodIds = [];
    String? failureMessage;
    String? noSlotsCategoryId;

    // Store quantities before any operations
    final originalQuantities = Map<int, int>.from(quantities);

    // Clear cart if adding from a different kitchen
    if (currentKitchenId != null && currentKitchenId != kitchenId.toString()) {
      final success = await apiService.removeAllCartItems();
      if (!success) {
        NotificationHelper.show(
          'Error',
          'Failed to clear previous cart items',
          mainButton: TextButton(
            onPressed: () => addToCart(),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.primaryColororange,
              ),
            ),
          ),
        );
        isAddingToCart.value = false;
        Logger().e('Failed to clear cart for new kitchen $kitchenId');
        return false;
      }
      Logger().i('Cleared cart for new kitchen $kitchenId');
    }

    // Update current kitchen ID
    await storageService.setCurrentKitchenId(kitchenId.toString());

    // Add new items to cart
    for (var entry in originalQuantities.entries) {
      final foodId = entry.key;
      final quantity = entry.value;
      String? categoryName;

      // Prioritize checking the active category
      String? activeCategoryId;
      if (isCurriesAndSidesSelected.value) {
        activeCategoryId = curriesAndSidesCategoryId;
      } else if (tabDataList.isNotEmpty &&
          selectedTabIndex.value < tabDataList.length) {
        activeCategoryId = tabDataList[selectedTabIndex.value]['categoryId'];
      }

      // Check active category first
      if (activeCategoryId != null &&
          foodsByCategory.containsKey(activeCategoryId)) {
        final food = foodsByCategory[activeCategoryId]
            ?.firstWhereOrNull((f) => f.id == foodId);
        if (food != null) {
          // Send the category ID directly
          categoryName = activeCategoryId;
        }
      }

      // Fallback: search all other loaded categories if not found in active category
      if (categoryName == null) {
        for (var categoryId in foodsByCategory.keys) {
          // Skip active category as we already checked it
          if (categoryId == activeCategoryId) continue;

          final food = foodsByCategory[categoryId]
              ?.firstWhereOrNull((f) => f.id == foodId);
          if (food != null) {
            // Send the category ID directly
            categoryName = categoryId;
            break;
          }
        }
      }

      final cartItem = {
        'id': null,
        'quantity': quantity,
        'food_id': foodId.toString(),
        'user_id': storageService.getUserId()?.toString() ?? '',
        // 'coupon_id': '16',
        'food_category_type': categoryName ?? 'Unknown',
        'extras': [],
        'api_token': storageService.getUserToken() ?? '',
        'reset': '0',
        'enjoy': enjoy,
        if (dayDuration != null) 'day_duration': dayDuration,
      };
      Logger().d('Sending cart item: $cartItem');

      final result = await apiService.addCartItem(cartItem);
      if (result.success) {
        addedItems++;
        quantities.remove(foodId); // Remove only successful items
      } else {
        failedFoodIds.add(foodId);
        final message = result.message?.trim();
        if (failureMessage == null && message != null && message.isNotEmpty) {
          failureMessage = message;
        }
        if (enjoy == 1 && message?.toLowerCase().contains('slot') == true) {
          noSlotsCategoryId ??= categoryName ?? activeCategoryId;
        }
      }
    }

    isAddingToCart.value = false;
    quantities.refresh();

    if (failedFoodIds.isEmpty) {
      // Store the count of successfully added items
      addedItemsCount.value = addedItems;

      showGoToCart.value = true;

      // Navigate to cart once after all items have been added successfully.
      navigateToCart();
      return true;
    } else {
      if (noSlotsCategoryId != null) {
        final unavailableSlot = noSlotsCategoryId == curriesAndSidesCategoryId
            ? {
                'name': 'Curries & Sides',
                'timing': getCurriesAndSidesTiming(),
              }
            : tabDataList.firstWhereOrNull(
                (tab) => tab['categoryId'] == noSlotsCategoryId,
              );

        if (unavailableSlot != null) {
          final shouldSwitch = await _showSlotCompletedDialog(
            unavailableSlot['name']!,
            unavailableSlot['timing']!,
            fromOrderNow: true,
          );
          if (shouldSwitch == true) {
            await _switchToPreorderTomorrow(kitchenId);
          }
          Logger().e('No Order Now slots available for $noSlotsCategoryId');
          return false;
        }
      }

      if (failureMessage != null) {
        NotificationHelper.show(
          'Error',
          failureMessage,
          duration: const Duration(seconds: 5),
        );
      } else {
        NotificationHelper.show(
          'Error',
          'Failed to add ${failedFoodIds.length} item${failedFoodIds.length == 1 ? '' : 's'} (ID${failedFoodIds.length == 1 ? '' : 's'}: ${failedFoodIds.join(', ')})',
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () => addToCart(),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.primaryColororange,
              ),
            ),
          ),
        );
      }
      Logger().e('Failed to add cart items: $failedFoodIds');
      return false;
    }
  }

  // CHANGE: Modified toggleFavorite to call API for food
  Future<void> toggleFavorite(int foodId) async {
    final isCurrentlyFavorite = favorites[foodId] ?? false;
    favorites[foodId] = !isCurrentlyFavorite;
    favorites.refresh();
    Logger().i('Favorite toggled for foodId $foodId: ${favorites[foodId]}');

    // Call API to favorite/unfavorite food
    final success = await apiService.favoriteFood(foodId);
    if (!success) {
      // Revert on failure
      favorites[foodId] = isCurrentlyFavorite;
      favorites.refresh();
      NotificationHelper.show(
          'Error', 'Failed to update favorite status for food');
      Logger().e('Failed to update favorite for foodId $foodId');
    }
  }

  // CHANGE: Added method to favorite kitchen
  Future<void> favoriteKitchen(int kitchenId) async {
    final wasFavorite = isKitchenFavorite.value;
    isKitchenFavorite.value = !wasFavorite;
    final success = await apiService.favoriteKitchen(kitchenId);
    if (success) {
      NotificationHelper.show('Success', 'Kitchen added to favorites');
      Logger().i('Kitchen $kitchenId favorited');
    } else {
      isKitchenFavorite.value = wasFavorite;
      NotificationHelper.show('Error', 'Failed to favorite kitchen');
      Logger().e('Failed to favorite kitchen $kitchenId');
    }
  }

  double get cartTotal {
    double total = 0;

    for (final category in foodsByCategory.values) {
      for (final food in category) {
        final qty = quantities[food.id] ?? 0;

        if (qty > 0) {
          total += (double.tryParse(food.price ?? "0") ?? 0) * qty;
        }
      }
    }

    return total;
  }

  double get couponSavings {
    final coupon = appliedCoupon.value;
    if (coupon == null || totalItems.value == 0) {
      return 0;
    }

    final double total = cartTotal;
    final double discountValue = coupon.discount?.toDouble() ?? 0;
    final String discountType = coupon.discountType?.toLowerCase() ?? 'fixed';
    final double maxDiscount =
        coupon.maxDiscount?.toDouble() ?? double.infinity;

    double savings;
    if (discountType == 'percentage') {
      savings = total * discountValue / 100;
      if (savings > maxDiscount) {
        savings = maxDiscount;
      }
    } else {
      savings = discountValue;
    }

    if (savings > total) {
      savings = total;
    }

    return savings;
  }

  double get totalSavings {
    double savings = 0;

    for (final category in foodsByCategory.values) {
      for (final food in category) {
        final qty = quantities[food.id] ?? 0;

        if (qty > 0) {
          final mrp = double.tryParse(food.price ?? "0") ?? 0;

          final selling = double.tryParse(food.price ?? "0") ?? 0;

          savings += (mrp - selling) * qty;
        }
      }
    }

    return savings + couponSavings;
  }

  String get estimatedDeliveryTime {
    final now = DateTime.now();

    final delivery = now.add(
      const Duration(minutes: 50),
    );

    return DateFormat(
      "h:mm a",
    ).format(delivery);
  }

  @override
  void onClose() {
    _quantityWorker?.dispose();
    showGoToCart.value = false;
    addedItemsCount.value = 0;
    if (tabController != null) {
      if (_tabControllerListener != null) {
        tabController!.removeListener(_tabControllerListener!);
      }
      tabController!.dispose();
      tabController = null;
      _tabControllerListener = null;
    }
    super.onClose();
  }
}

extension TimeOfDayExtension on TimeOfDay {
  bool isAfter(TimeOfDay other) {
    return hour > other.hour || (hour == other.hour && minute > other.minute);
  }

  bool isBefore(TimeOfDay other) {
    return hour < other.hour || (hour == other.hour && minute < other.minute);
  }
}
