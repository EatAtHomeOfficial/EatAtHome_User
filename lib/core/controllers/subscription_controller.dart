import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfdropcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentcomponents/cfpaymentcomponent.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cftheme/cftheme.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';

import '../../features/subscription/widgets/calender_picker.dart';
import '../controllers/home_controller.dart';
import '../data/models/subscriptionDetail_model.dart';
import '../data/models/subscriptionList_model.dart';
import '../data/models/subscriptionPending_model.dart';
import '../data/models/subscriptionMyOrders_model.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';
import '../routes/app_router.dart';
import '../config/app_config.dart';
import '../utils/constants/app_color_constants.dart';
import '../utils/widgets/locationList_modal.dart';
import '../utils/subscription_pricing.dart';
import '../utils/notification_helper.dart';

class SubscriptionController extends GetxController
    with GetTickerProviderStateMixin {
  double subscriptionDeliveryFee(SubscriptionPendingData subscription) =>
      SubscriptionPricing.forSubscription(
          subscription, subscriptionDetail.value?.data?.durationOptions ?? []);

  // ────── Screen 1 ──────
  var selectedType = ''.obs;
  var isPremiumEnabled = false.obs;

  // ────── Screen 2 ──────
  final Rxn<SubscriptionDetail> subscriptionDetail = Rxn<SubscriptionDetail>();

  final isLoadingMeals = true.obs;

  // Breakfast/Lunch/Dinner lists
  final breakfastMenus = <Menu>[].obs;
  final lunchMenus = <Menu>[].obs;
  final dinnerMenus = <Menu>[].obs;

  String breakfastPrice = "";
  String lunchPrice = "";
  String dinnerPrice = "";
  String breakfastPriceNonVeg = "";
  String lunchPriceNonVeg = "";
  String dinnerPriceNonVeg = "";
  var breakfastCount = 0.obs;
  var lunchCount = 0.obs;
  var dinnerCount = 0.obs;

  var showBreakfastMenu = false.obs;
  var showLunchMenu = false.obs;
  var showDinnerMenu = false.obs;

  var breakfastIsVeg = true.obs;
  var lunchIsVeg = true.obs;
  var dinnerIsVeg = true.obs;

  var selectedDuration = ''.obs; // 0-3 days | Weekly | Monthly
  final RxnInt selectedDurationOptionId = RxnInt();
  var excludeWeekends = false.obs;

  // MAIN RANGE
  var selectedDateRange = Rx<DateTimeRange?>(null);

  // Alternative days (EXTRA user-picked dates)
  var alternativePickedDates = <DateTime>[].obs;

  // // ────── Static data ──────
  // final List<String> breakfastMenus = ['Idli', 'Dosa', 'Poha', 'Upma'];
  // final List<String> lunchMenus = [
  //   'Dal Rice',
  //   'Roti Sabzi',
  //   'Biryani',
  //   'Thali'
  // ];
  // final List<String> dinnerMenus = ['Chapati', 'Paneer', 'Soup', 'Salad'];
  final String fullAddress = '36M6+X3J, Chennai, Tamil Nadu - 600040';

  bool get hasMeals =>
      breakfastCount.value + lunchCount.value + dinnerCount.value > 0;

  bool hasPendingMeals(SubscriptionPendingData subscription) =>
      (int.tryParse(subscription.breakfastQuantity ?? '0') ?? 0) > 0 ||
      (int.tryParse(subscription.lunchQuantity ?? '0') ?? 0) > 0 ||
      (int.tryParse(subscription.dinnerQuantity ?? '0') ?? 0) > 0;

  double _subscriptionGrandTotal(SubscriptionPendingData subscription) {
    final subtotal = double.tryParse(subscription.totalAmount ?? '0') ?? 0;
    final deliveryFee = subscriptionDeliveryFee(subscription);
    final taxes = double.tryParse(subscription.taxes ?? '0') ?? 0;
    final taxableBase = subtotal + deliveryFee;
    return taxableBase + taxableBase * taxes;
  }

  late TabController tabController;
  bool _isTabControllerDisposed = false;
  final RxBool isLoadingBanner = true.obs;
  final ApiService _apiService = Get.find<ApiService>();
  final List<String> bannerss = [];
  final RxInt currentCarouselIndex = 0.obs;
  final Logger logger = Logger();
  final Rxn<SubscriptionList> subscriptionData = Rxn<SubscriptionList>();
  var isLoadingPlans = true.obs;
  final StorageService _storageService = Get.find<StorageService>();
  RxString banner = "".obs;

  // ────── Cart Screen ──────
  final Rxn<SubscriptionPendingData> pendingSubscription =
      Rxn<SubscriptionPendingData>();
  var isLoadingPendingSubscription = true.obs;
  final TextEditingController userInstructionsController =
      TextEditingController();
  final RxBool isEditMode = false.obs;

  // ────── My Orders Screen ──────
  final RxList<SubscriptionMyOrderData> mySubscriptionOrders =
      <SubscriptionMyOrderData>[].obs;
  var isLoadingMyOrders = true.obs;
  RxString userName = "".obs;

  @override
  void onInit() {
    super.onInit();

    tabController = TabController(length: 3, vsync: this);

    // Rebuild when tab changes
    tabController.addListener(() {
      update();
    });

    // fetchBanners();
    // fetchSubscriptionPlans();
    userName.value = _storageService.getUserProfile()?["user_name"] ?? "";
  }

  void changeTabBarView(int index) {
    if (_isTabControllerDisposed) {
      return;
    }

    logger.d("getting tab value ====>$index");
    tabController.index = index;
    if (index == 0) {
      showLunchMenu.value = false;
      showDinnerMenu.value = false;
    } else if (index == 1) {
      showBreakfastMenu.value = false;
      showDinnerMenu.value = false;
    } else if (index == 2) {
      showBreakfastMenu.value = false;
      showLunchMenu.value = false;
    }

    update();
  }

  int get currentTabIndex => _isTabControllerDisposed ? 0 : tabController.index;

  void changeCarouselIndex(int index) {
    currentCarouselIndex.value = index;
  }

  bool get isPremiumPlanSelected =>
      selectedType.value.toLowerCase() == 'premium';

  void selectPlanType(String type) {
    selectedType.value = type;
  }

  int _getPlanIdForSelectedType() {
    final plans = subscriptionData.value?.data?.planType;
    if (plans == null || plans.isEmpty) return 1;

    if (selectedType.value.toLowerCase() == 'premium') {
      final premiumPlan =
          plans.firstWhereOrNull((p) => p.planName?.toLowerCase() == 'premium');
      if (premiumPlan?.planId != null) {
        return premiumPlan!.planId!;
      }
    }

    final standardPlan =
        plans.firstWhereOrNull((p) => p.planName?.toLowerCase() == 'standard');
    return standardPlan?.planId ?? plans.first.planId ?? 1;
  }

  // Future<void> fetchBanners() async {
  //   try {
  //     isLoadingBanner.value = true;
  //     final response = await _apiService.getOffers();

  //     for (var res in response!.data) {
  //       banners.add(res.media.first.url.toString());
  //     }
  //   } catch (e) {
  //     logger.e('Error fetching banners: $e');
  //     Get.snackbar('Error', 'Failed to load banners');
  //   } finally {
  //     isLoadingBanner.value = false;
  //   }
  // }

  Future<void> fetchSubscriptionPlans() async {
    try {
      isLoadingPlans.value = true;
      final result = await _apiService.getSubscriptionPlans();

      subscriptionData.value = result;

      // Set dynamic Standard & Premium availability
      if (result.data?.planType != null) {
        final premium = result.data!.planType!
            .firstWhereOrNull((p) => p.planName == "Premium");

        isPremiumEnabled.value = premium?.isEnabled ?? false;
      }
      if (result.data!.planType!.isNotEmpty) {
        banner.value = result.data!.banner ?? "";
      }
    } catch (e) {
      logger.e("Plan fetch error: $e");
      NotificationHelper.show("Error", "Failed to load subscription plans");
    } finally {
      isLoadingPlans.value = false;
    }
  }

  Future<void> fetchSubscriptionMeals() async {
    try {
      isLoadingMeals.value = true;

      final response = await _apiService.getSubscriptionMeal(
        _getPlanIdForSelectedType(),
      );

      if (response == null || response.data == null) {
        NotificationHelper.show("Error", "Unable to load meals");
        return;
      }

      subscriptionDetail.value = response;

      if (isPremiumPlanSelected) {
        breakfastIsVeg.value = true;
        lunchIsVeg.value = true;
        dinnerIsVeg.value = true;
      }

      // extract meals
      for (var meal in response.data!.meals!) {
        if (meal.type == "Breakfast") {
          breakfastMenus.assignAll(meal.menu!);
          breakfastPrice = meal.price ?? "";
          breakfastPriceNonVeg = meal.priceNonVeg ?? meal.price ?? "";
        }
        if (meal.type == "Lunch") {
          lunchMenus.assignAll(meal.menu!);
          lunchPrice = meal.price ?? "";
          lunchPriceNonVeg = meal.priceNonVeg ?? meal.price ?? "";
        }
        if (meal.type == "Dinner") {
          dinnerMenus.assignAll(meal.menu!);
          dinnerPrice = meal.price ?? "";
          dinnerPriceNonVeg = meal.priceNonVeg ?? meal.price ?? "";
        }
      }

      // Only set default duration if user hasn't selected one yet
      if (selectedDuration.value.isEmpty) {
        selectedDuration.value =
            response.data!.durationOptions!.first.label.toString();
        // Auto-select date range when duration is set for the first time
        _autoSelectDateRange();
      }
      // If user has already made selections, preserve them and just update the response data
    } catch (e) {
      logger.e("❌ Meal Fetch Error: $e");
    } finally {
      isLoadingMeals.value = false;
    }
  }

  // Auto-select date range based on selected duration
  // Made public so it can be called from the UI when duration changes
  void autoSelectDateRange() {
    if (selectedDuration.value.isEmpty) return;

    // Start from tomorrow - properly handle month/year boundaries
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    // Normalize to date only (remove time component)
    final startDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    final endDate = calculateEndDate(startDate);

    selectedDateRange.value = DateTimeRange(start: startDate, end: endDate);
    alternativePickedDates.clear();
  }

  // Private method for internal use
  void _autoSelectDateRange() {
    autoSelectDateRange();
  }

  void openCalendar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => CustomCalendarPicker(controller: this),
    );
  }

  // Set start date and auto-end
  void setStartDate(DateTime start) {
    final end = calculateEndDate(start);
    selectedDateRange.value = DateTimeRange(start: start, end: end);
    alternativePickedDates.clear();
  }

  // Recalculate date range when exclude weekends is toggled
  void updateDateRangeForExcludeWeekends() {
    if (selectedDateRange.value == null) return;

    final start = selectedDateRange.value!.start;
    final end = calculateEndDate(start);
    selectedDateRange.value = DateTimeRange(start: start, end: end);
  }

  // Auto calculate end - Dynamic based on duration options
  DateTime calculateEndDate(DateTime start) {
    final options = subscriptionDetail.value?.data?.durationOptions;
    final option = options?.firstWhereOrNull((option) =>
        option.id == selectedDurationOptionId.value ||
        option.label?.toLowerCase() == selectedDuration.value.toLowerCase());
    final cycleDays = SubscriptionPricing.days(option: option);
    final daysNeeded = cycleDays > 0 ? cycleDays : 7;

    // Handle all cases with excludeWeekends (non-monthly or monthly)
    if (excludeWeekends.value) {
      // Count working days
      DateTime current = start;
      int workingDaysCount = 0;

      while (workingDaysCount < daysNeeded) {
        if (current.weekday != DateTime.saturday &&
            current.weekday != DateTime.sunday) {
          workingDaysCount++;
          if (workingDaysCount == daysNeeded) {
            return current;
          }
        }
        current = current.add(const Duration(days: 1));
      }

      return current;
    } else {
      // Calendar days without excluding weekends
      return start.add(Duration(days: daysNeeded - 1));
    }
  }

  // ⭐ FIX: helper for calendar widget
  DateTime calculateEndDateForCustomCalendar(DateTime start) {
    return calculateEndDate(start);
  }

  // Future-only
  bool isFutureDate(DateTime day) {
    final today = DateTime.now();
    return day.isAfter(DateTime(today.year, today.month, today.day));
  }

  // Highlight range
  bool isInSelectedRange(DateTime day) {
    if (selectedDateRange.value == null) return false;
    final r = selectedDateRange.value!;
    return day.isAtSameMomentAs(r.start) ||
        day.isAtSameMomentAs(r.end) ||
        (day.isAfter(r.start) && day.isBefore(r.end));
  }

  // Add alternative days
  void addAlternativeDay(DateTime day) {
    if (!isFutureDate(day)) return;

    if (selectedDateRange.value == null) {
      setStartDate(day);
      return;
    }

    if (!alternativePickedDates.contains(day)) {
      alternativePickedDates.add(day);
    }

    // extend range if needed
    if (day.isAfter(selectedDateRange.value!.end)) {
      selectedDateRange.value =
          DateTimeRange(start: selectedDateRange.value!.start, end: day);
    }
  }

  // ───────────────────────────────────────────────────────────
  // RESET
  // ───────────────────────────────────────────────────────────
  void reset() {
    breakfastCount.value = lunchCount.value = dinnerCount.value = 0;
    selectedDateRange.value = null;
    alternativePickedDates.clear();
    excludeWeekends.value = false;
  }

  int? _getSelectedDurationOptionId() {
    // explicit selection wins
    if (selectedDurationOptionId.value != null) {
      return selectedDurationOptionId.value;
    }

    final options = subscriptionDetail.value?.data?.durationOptions;
    if (options == null || options.isEmpty) return null;

    final match = options.firstWhereOrNull((opt) =>
        opt.label?.toLowerCase() == selectedDuration.value.toLowerCase());
    return match?.id;
  }

  void setSelectedDurationOption(int? id, {String? label}) {
    selectedDurationOptionId.value = id;
    if (label != null) {
      selectedDuration.value = label;
    } else if (id != null) {
      final options = subscriptionDetail.value?.data?.durationOptions;
      final opt = options?.firstWhereOrNull((o) => o.id == id);
      if (opt != null) {
        selectedDuration.value = opt.label ?? '';
      }
    }
    // when duration changes, recompute range respecting exclude weekends
    if (selectedDateRange.value != null) {
      updateDateRangeForExcludeWeekends();
    } else {
      _autoSelectDateRange();
    }
  }

  void populateFromPendingSubscription(SubscriptionPendingData sub) {
    breakfastCount.value =
        int.tryParse(sub.breakfastQuantity ?? '0') ?? breakfastCount.value;
    lunchCount.value =
        int.tryParse(sub.lunchQuantity ?? '0') ?? lunchCount.value;
    dinnerCount.value =
        int.tryParse(sub.dinnerQuantity ?? '0') ?? dinnerCount.value;

    if (sub.isBreakfastVegNonVeg != null) {
      breakfastIsVeg.value = sub.isBreakfastVegNonVeg!;
    }
    if (sub.isLunchVegNonVeg != null) {
      lunchIsVeg.value = sub.isLunchVegNonVeg!;
    }
    if (sub.isDinnerVegNonVeg != null) {
      dinnerIsVeg.value = sub.isDinnerVegNonVeg!;
    }

    // duration option id if present
    if (sub.durationOptionId != null) {
      final parsedId = int.tryParse(sub.durationOptionId!);
      setSelectedDurationOption(parsedId);
    }

    excludeWeekends.value = sub.isExcludeSaturdaySunday == '1';

    // dates
    if (sub.startDate != null && sub.endDate != null) {
      try {
        final start = DateTime.parse(sub.startDate!);
        final end = DateTime.parse(sub.endDate!);
        selectedDateRange.value = DateTimeRange(start: start, end: end);
      } catch (_) {
        // ignore parse errors
      }
    }

    // instructions
    if (sub.addedInstruction != null) {
      userInstructionsController.text = sub.addedInstruction!;
    }
  }

  void setEditMode(bool value) {
    isEditMode.value = value;
  }

  void _syncPendingSubscriptionFromCurrentState() {
    final existing = pendingSubscription.value;
    pendingSubscription.value = SubscriptionPendingData(
      id: existing?.id,
      userId: existing?.userId,
      planId: existing?.planId,
      orderId: existing?.orderId,
      addedInstruction: userInstructionsController.text.trim().isNotEmpty
          ? userInstructionsController.text.trim()
          : existing?.addedInstruction,
      paymentStatus: existing?.paymentStatus,
      paymentId: existing?.paymentId,
      addressId: existing?.addressId,
      latitude: existing?.latitude,
      longitude: existing?.longitude,
      mealType: existing?.mealType,
      mealQuantity: existing?.mealQuantity,
      durationOptionId: existing?.durationOptionId,
      isExcludeSaturdaySunday: excludeWeekends.value ? '1' : '0',
      startDate: existing?.startDate,
      endDate: existing?.endDate,
      totalAmount: existing?.totalAmount,
      deliveryFee: existing?.deliveryFee,
      taxes: existing?.taxes,
      createdAt: existing?.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
      breakfastQuantity: breakfastCount.value.toString(),
      lunchQuantity: lunchCount.value.toString(),
      dinnerQuantity: dinnerCount.value.toString(),
      isBreakfastVegNonVeg: breakfastIsVeg.value,
      isLunchVegNonVeg: lunchIsVeg.value,
      isDinnerVegNonVeg: dinnerIsVeg.value,
    );
  }

  /// Ensure a delivery address exists; if missing, prompt the user to pick one.
  bool ensureAddressSelected(BuildContext context) {
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);

    final selectedAddressId = homeController.selectedAddressId.value;
    if (selectedAddressId == null || selectedAddressId <= 0) {
      NotificationHelper.show('Error', 'Please select a delivery address');
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const AddressSelectionModal(),
      );
      return false;
    }
    return true;
  }

  Future<void> createSubscription(
    BuildContext context, {
    bool fromCart = false,
  }) async {
    if (!hasMeals && !fromCart) {
      NotificationHelper.show('Select Meals', 'Please select at least one meal quantity');
      return;
    }

    if (selectedDateRange.value == null) {
      NotificationHelper.show('Select Dates', 'Please choose your subscription dates');
      return;
    }

    // Ensure address selected; if not, prompt user
    if (!ensureAddressSelected(context)) {
      return;
    }

    final userId = _storageService.getUserId();
    if (userId == null) {
      NotificationHelper.show('Not logged in', 'Please login to create a subscription');
      return;
    }

    final durationOptionId = _getSelectedDurationOptionId();

    // Get selected address from HomeController (ensure it's registered)
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);
    final selectedAddressMap = homeController.selectedAddress.value;
    final selectedAddressId = homeController.selectedAddressId.value;

    double _parseDouble(dynamic value, double fallback) {
      if (value == null) return fallback;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? fallback;
      }
      return fallback;
    }

    final range = selectedDateRange.value!;
    final start =
        DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);

    final planId = _getPlanIdForSelectedType();
    final existingSubscriptionId = pendingSubscription.value?.id;

    // Resolve latitude and longitude from selected address (or fallback)
    final latitude = _parseDouble(selectedAddressMap?['latitude'], 0.0);
    final longitude = _parseDouble(selectedAddressMap?['longitude'], 0.0);

    // Build payload with proper data types
    // Note: API might expect numbers for IDs and quantities, strings for dates and flags
    final payload = <String, dynamic>{
      "plan_id": planId,
      "user_id": userId,
      "delivery_fee": SubscriptionPricing.deliveryFee(
          days: SubscriptionPricing.days(
              option: subscriptionDetail.value?.data?.durationOptions
                  ?.firstWhereOrNull((option) => option.id == durationOptionId),
              start: start,
              end: end,
              excludeWeekends: excludeWeekends.value),
          breakfast: breakfastCount.value,
          lunch: lunchCount.value,
          dinner: dinnerCount.value),
      if (existingSubscriptionId != null) "id": existingSubscriptionId,
      if (existingSubscriptionId != null)
        "subscription_id": existingSubscriptionId,
      if (selectedAddressId != null && selectedAddressId > 0)
        "address_id": selectedAddressId,
      "latitude": latitude.toString(),
      "longitude": longitude.toString(),
      "breakfast_quantity": breakfastCount.value,
      "lunch_quantity": lunchCount.value,
      "dinner_quantity": dinnerCount.value,
      if (durationOptionId != null) "duration_option_id": durationOptionId,
      "is_exclude_saturday_sunday": excludeWeekends.value ? "1" : "0",
      "is_breakfast_veg_non_veg": breakfastIsVeg.value,
      "is_lunch_veg_non_veg": lunchIsVeg.value,
      "is_dinner_veg_non_veg": dinnerIsVeg.value,
      "added_instruction": userInstructionsController.text.trim().isNotEmpty
          ? userInstructionsController.text.trim()
          : "Leave at door step",
      "start_date":
          "${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}",
      "end_date":
          "${end.year.toString().padLeft(4, '0')}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}",
    };

    logger.i("Subscription payload being sent: $payload");
    logger.i("Payload JSON: ${payload.toString()}");

    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await _apiService.createMealSubscription(payload);
      Get.back(); // close loader

      if (response != null && response.success) {
        NotificationHelper.show(
            'Success',
            response.message.isNotEmpty
                ? response.message
                : 'Subscription updated');
        if (fromCart) {
          _syncPendingSubscriptionFromCurrentState();
          await fetchPendingSubscription();
          setEditMode(false);
          update();
          if (!hasMeals) {
            Get.offNamed(AppRoutes.subscriptionMeal);
          }
        } else {
          // Navigate to subscription cart after successful creation
          Get.toNamed(AppRoutes.subscriptionCart);
        }
      } else {
        final errorMsg = response?.message ?? 'Failed to create subscription';
        logger.e("Subscription creation failed: $errorMsg");
        NotificationHelper.show('Error', errorMsg);
      }
    } catch (e) {
      Get.back();
      logger.e("Subscription create error: $e");
      logger.e("Error stack trace: ${StackTrace.current}");

      // Show more detailed error message
      String errorMessage = 'Something went wrong. Please try again.';
      if (e.toString().contains('400')) {
        errorMessage =
            'Invalid request. Please check your subscription details.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Session expired. Please login again.';
      } else if (e.toString().contains('500')) {
        errorMessage = 'Server error. Please try again later.';
      }

      NotificationHelper.show('Error', errorMessage);
    }
  }

  // ───────────────────────────────────────────────────────────
  // FETCH PENDING SUBSCRIPTION
  // ───────────────────────────────────────────────────────────
  Future<void> fetchPendingSubscription() async {
    try {
      isLoadingPendingSubscription.value = true;
      final userId = _storageService.getUserId();
      if (userId == null) {
        logger.e("No user ID available for fetching pending subscription");
        return;
      }

      final response = await _apiService.getPendingSubscription(userId);
      if (response != null && response.success) {
        pendingSubscription.value = response.data;
        logger.i("Pending subscription fetched successfully");
      } else {
        logger.e("Failed to fetch pending subscription");
      }
    } catch (e) {
      logger.e("Error fetching pending subscription: $e");
      NotificationHelper.show('Error', 'Failed to load subscription cart');
    } finally {
      isLoadingPendingSubscription.value = false;
    }
  }

  // ───────────────────────────────────────────────────────────
  // SUBSCRIPTION PAYMENT FLOW
  // ───────────────────────────────────────────────────────────
  Future<void> initiateSubscriptionPayment(BuildContext context) async {
    final subscription = pendingSubscription.value;
    if (subscription == null) {
      NotificationHelper.show('Error', 'No subscription found');
      return;
    }

    if (!hasPendingMeals(subscription)) {
      NotificationHelper.show('Select Meals', 'Please select at least one meal quantity');
      Get.offNamed(AppRoutes.subscriptionMeal);
      return;
    }

    final grandTotal = _subscriptionGrandTotal(subscription);
    if (!grandTotal.isFinite || grandTotal <= 0) {
      NotificationHelper.show(
          'Invalid Amount', 'Please update your subscription before payment');
      setEditMode(true);
      return;
    }

    final userId = _storageService.getUserId();
    if (userId == null) {
      NotificationHelper.show('Error', 'User not logged in');
      return;
    }

    final planId = int.tryParse(subscription.planId ?? '1') ?? 1;
    final userInstruction = userInstructionsController.text.trim();

    // Create subscription order
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final orderPayload = {
        "user_id": userId,
        "plan_id": planId,
        "added_instruction":
            userInstruction.isEmpty ? "Leave at door step" : userInstruction,
      };

      final orderResponse =
          await _apiService.createSubscriptionOrder(orderPayload);
      Get.back(); // Close loader

      if (orderResponse == null ||
          orderResponse['success'] != true ||
          orderResponse['order_id'] == null) {
        logger.e('Failed to create subscription order');
        NotificationHelper.show(
            'Error', orderResponse?['message'] ?? 'Failed to create order');
        _showFailurePopup(context, () => initiateSubscriptionPayment(context));
        return;
      }

      final orderId = orderResponse['order_id'].toString();
      logger.i('Subscription order created successfully: ID $orderId');

      // Navigate to payment gateway
      await _initiateCashfreePayment(
        context,
        orderId,
        subscription,
        userId: userId,
        planId: planId,
        userInstruction: userInstruction,
        allowRetryOnOrderExists: true,
      );
    } catch (e) {
      Get.back();
      logger.e('Error creating subscription order: $e');
      NotificationHelper.show('Error', 'An error occurred while creating order');
      _showFailurePopup(context, () => initiateSubscriptionPayment(context));
    }
  }

  Future<void> _initiateCashfreePayment(
    BuildContext context,
    String orderId,
    SubscriptionPendingData subscription, {
    required int userId,
    required int planId,
    required String userInstruction,
    bool allowRetryOnOrderExists = false,
  }) async {
    try {
      final grandTotal = _subscriptionGrandTotal(subscription);
      if (!grandTotal.isFinite || grandTotal <= 0) {
        NotificationHelper.show(
            'Invalid Amount', 'Please update your subscription before payment');
        setEditMode(true);
        return;
      }

      final cashfreePayload = {
        "order_amount": grandTotal,
        "order_id": orderId,
        "order_currency": "INR",
        "customer_details": {
          "customer_id": _storageService.getUserId()?.toString() ?? "1321",
          "customer_name":
              _storageService.getUserProfile()?["user_name"] ?? "Unknown",
          "customer_email": _storageService.getUserProfile()?["user_email"] ??
              "user@example.com",
          "customer_phone":
              _storageService.getUserProfile()?["user_mobile_number"] ??
                  "1234567890",
        },
        "order_meta": {
          "notify_url": "https://test.cashfree.com",
          "return_url": "https://eatathome.in/payment-callback",
        },
        "order_note": orderId,
      };

      final sessionResponse =
          await _apiService.createCashfreeSession(cashfreePayload);
      if (sessionResponse == null ||
          sessionResponse['payment_session_id'] == null) {
        // Handle order already exists by creating a fresh order once
        if (sessionResponse != null &&
            sessionResponse['error_code'] == 'order_already_exists' &&
            allowRetryOnOrderExists) {
          logger.w(
              'Cashfree order already exists. Retrying with new order id...');
          final newOrderPayload = {
            "user_id": userId,
            "plan_id": planId,
            "added_instruction": userInstruction.isEmpty
                ? "Leave at door step"
                : userInstruction,
          };
          final newOrderResponse =
              await _apiService.createSubscriptionOrder(newOrderPayload);
          if (newOrderResponse != null &&
              newOrderResponse['success'] == true &&
              newOrderResponse['order_id'] != null) {
            final newOrderId = newOrderResponse['order_id'].toString();
            logger.i('Retrying Cashfree with new order id: $newOrderId');
            await _initiateCashfreePayment(
              context,
              newOrderId,
              subscription,
              userId: userId,
              planId: planId,
              userInstruction: userInstruction,
              allowRetryOnOrderExists: false,
            );
            return;
          }
        }

        logger.e('Failed to create Cashfree session');
        if (sessionResponse?['code'] == 'order_amount_invalid') {
          NotificationHelper.show('Invalid Amount',
              'Your subscription total is invalid. Please update your meals.');
          setEditMode(true);
        } else {
          NotificationHelper.show('Error', 'Failed to create payment session');
          _showFailurePopup(
              context, () => initiateSubscriptionPayment(context));
        }
        return;
      }

      final session = CFSessionBuilder()
          .setEnvironment(APIConfig.environmentBuild == Environments.PRO
              ? CFEnvironment.PRODUCTION
              : CFEnvironment.SANDBOX)
          .setOrderId(sessionResponse['order_id'])
          .setPaymentSessionId(sessionResponse['payment_session_id'])
          .build();

      final paymentComponent = CFPaymentComponentBuilder().setComponents([
        CFPaymentModes.CARD,
        CFPaymentModes.NETBANKING,
        CFPaymentModes.WALLET,
        CFPaymentModes.UPI,
        CFPaymentModes.EMI,
      ]).build();
      final theme = CFThemeBuilder()
          .setNavigationBarBackgroundColorColor("#C73C1B")
          .setPrimaryFont("Menlo")
          .setSecondaryFont("Futura")
          .build();

      final cfDropCheckoutPayment = CFDropCheckoutPaymentBuilder()
          .setSession(session)
          .setPaymentComponent(paymentComponent)
          .setTheme(theme)
          .build();

      final cfPaymentGatewayService = CFPaymentGatewayService();
      cfPaymentGatewayService.setCallback(
        (String orderId) {
          final paymentResponse = {
            'status': 'success',
            'order_id': orderId,
          };
          logger.i('Cashfree SDK success callback response: $paymentResponse');
          _verifySubscriptionPaymentStatus(context, orderId);
        },
        (error, String orderId) {
          logger.e(
              'Cashfree payment error: ${error.getMessage()} for order: $orderId');
          NotificationHelper.show('Error', 'Payment failed: ${error.getMessage()}');
          _showFailurePopup(
              context, () => initiateSubscriptionPayment(context));
        },
      );

      try {
        await cfPaymentGatewayService.doPayment(cfDropCheckoutPayment);
      } on CFException catch (e) {
        logger.e('Cashfree payment exception: ${e.message}');
        NotificationHelper.show('Error', 'Payment failed: ${e.message}');
        _showFailurePopup(context, () => initiateSubscriptionPayment(context));
      }
    } catch (e) {
      logger.e('Error initiating Cashfree payment: $e');
      NotificationHelper.show('Error', 'An error occurred during payment');
      _showFailurePopup(context, () => initiateSubscriptionPayment(context));
    }
  }

  Future<void> _verifySubscriptionPaymentStatus(
    BuildContext context,
    String orderId,
  ) async {
    try {
      final userId = _storageService.getUserId();
      if (userId == null) {
        logger.e('User ID not available for payment update');
        return;
      }

      final updatePayload = {
        'user_id': userId,
        'order_id': int.tryParse(orderId) ?? 0,
        'payment_status': 'success',
        'payment_id': orderId,
      };

      final updateSuccess =
          await _apiService.updateSubscriptionPayment(updatePayload);
      if (updateSuccess) {
        _showSuccessPopup(context);
        // Clear user instructions
        userInstructionsController.clear();
        // Refresh pending subscription
        await fetchPendingSubscription();
      } else {
        logger.e('Failed to update subscription payment for order: $orderId');
        _showFailurePopup(context, () => initiateSubscriptionPayment(context));
      }
    } catch (e) {
      logger.e('Error verifying subscription payment status: $e');
      NotificationHelper.show('Error', 'Failed to verify payment status');
      _showFailurePopup(context, () => initiateSubscriptionPayment(context));
    }
  }

  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            Text(
              'Payment Successful',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your subscription order has been placed successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Get.offAllNamed(AppRoutes.introduction);
                  Get.offAllNamed(AppRoutes.dashboard,
                      arguments: {'initialIndex': 0});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColororange,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFailurePopup(BuildContext context, VoidCallback onRetry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Payment Failed',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('An error occurred during payment. Please try again.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry();
            },
            child: Text('Retry'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // FETCH MY SUBSCRIPTION ORDERS
  // ───────────────────────────────────────────────────────────
  Future<void> fetchMySubscriptionOrders() async {
    try {
      isLoadingMyOrders.value = true;
      final userId = _storageService.getUserId();
      if (userId == null) {
        logger.e("No user ID available for fetching subscription orders");
        return;
      }

      final response = await _apiService.getSubscriptionMyOrders(userId);
      if (response != null && response.success) {
        mySubscriptionOrders.assignAll(response.data ?? []);
        logger.i("Subscription orders fetched successfully");
      } else {
        logger.e("Failed to fetch subscription orders");
        NotificationHelper.show('Error', 'Failed to load subscription orders');
      }
    } catch (e) {
      logger.e("Error fetching subscription orders: $e");
      NotificationHelper.show('Error', 'Failed to load subscription orders');
    } finally {
      isLoadingMyOrders.value = false;
    }
  }

  // ───────────────────────────────────────────────────────────
  // DISPOSE
  // ───────────────────────────────────────────────────────────
  @override
  void onClose() {
    if (!_isTabControllerDisposed) {
      _isTabControllerDisposed = true;
      tabController.dispose();
    }
    userInstructionsController.dispose();
    super.onClose();
  }
}
