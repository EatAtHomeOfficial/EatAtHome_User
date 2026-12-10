import '../utils/widgets/payment_error_dialog.dart';
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfdropcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentcomponents/cfpaymentcomponent.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/api/cftheme/cftheme.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_config.dart';
import '../data/models/cart_model.dart';

import '../data/models/couponList_model.dart' as coupon_model;
import '../data/services/api_service.dart';
import '../utils/notification_helper.dart';
import '../data/services/storage_service.dart';
import '../utils/constants/app_color_constants.dart';
import '../utils/widgets/locationList_modal.dart';
import 'dashboard_controller.dart';
import 'home_controller.dart';

class CartController extends GetxController {
  final Logger logger = Logger();
  final ApiService apiService = Get.find<ApiService>();
  final RxString selectedPreOrderTime = ''.obs;
  final RxList<Item> cartItems = <Item>[].obs;
  final RxString deliveryAddressText = ''.obs;
  final RxString deliveryAddressType = ''.obs;
  // FIXED: Use Rx<int?> to support nullable int values
  final Rx<int?> deliveryAddressId = Rx<int?>(null);
  final RxString deliveryDistance = ''.obs;
  final RxString couponId = ''.obs;
  final RxDouble deliveryCharge = 0.0.obs;
  // store the original delivery charge received from backend so we can
  // re‑compute it when subtotal/distance change.  using `deliveryCharge`
  // directly in the calculation meant that once we cleared it the value
  // never came back even if the condition became true again.
  final RxDouble baseDeliveryCharge = 0.0.obs;
  final RxDouble porterDeliveryCharge = 0.0.obs;
  final RxnInt actualDeliveryCharge = RxnInt();
  final RxDouble couponAmount = 0.0.obs;
  final RxString averagePreparationTime = '30'.obs;
  final RxList<String> deliverySlots = <String>[].obs;
  final RxDouble subtotal = 0.0.obs;
  final RxDouble taxAmount = 0.0.obs;
  final RxDouble kitchenChargeAmount = 0.0.obs;
  final RxDouble total = 0.0.obs;
  final RxBool isLoading = false.obs;
  final RxInt enjoy = 1.obs;
  final HomeController _homeController = Get.find<HomeController>();
  final RxInt isHrs = 0.obs; // Added for hours/minutes
  final TextEditingController deliveryInstructionsController =
      TextEditingController();
  Worker? _addressIdWorker;
  bool _wasCartInitiallyEmpty =
      true; // Track if cart was empty when screen loaded

  final rewardSummary = Rxn<RewardSummary>();
  final isUpdatingRewards = false.obs;
  final rewardError = ''.obs;
  final rewardsNeedRefresh = false.obs;
  double get rewardDiscount => rewardSummary.value?.rewardDiscountAmount ?? 0;
  bool get isExclusiveKitchenCart {
    if (cartItems.isEmpty) return false;

    final restaurantId = cartItems.first.food?.restaurant?.id;
    return restaurantId != null &&
        _homeController.exclusiveKitchens
            .any((kitchen) => kitchen.id == restaurantId);
  }
  String get estimatedDeliveryLabel {
    if (selectedPreOrderTime.value.isNotEmpty) {
      return selectedPreOrderTime.value;
    }

    return enjoy.value == 1 && !isExclusiveKitchenCart
        ? '3 hrs'
        : '60 to 75 Mins';
  }

  Future<void> setRewardsApplied(bool apply) async {
    if (isUpdatingRewards.value || isLoading.value) return;
    final summary = rewardSummary.value;
    if (apply &&
        (summary?.isSystemEnabled != true ||
            summary?.canRedeem != true ||
            (summary?.availablePoints ?? 0) <= 0)) return;
    isUpdatingRewards.value = true;
    rewardError.value = '';
    try {
      final result = apply
          ? await apiService.applyCartRewardPoints()
          : await apiService.removeCartRewardPoints();
      if (result['success'] != true) {
        rewardError.value =
            result['message']?.toString() ?? 'Unable to update reward points.';
      }
    } on DioException catch (error) {
      final body = error.response?.data;
      rewardError.value = body is Map
          ? body['message']?.toString() ?? 'Unable to update reward points.'
          : 'Unable to update reward points. Please try again.';
    } catch (_) {
      rewardError.value = 'Unable to update reward points. Please try again.';
    } finally {
      rewardsNeedRefresh.value = true;
      await fetchCart();
      isUpdatingRewards.value = false;
    }
  }

  RxBool isCouponLoading = false.obs;

  RxList<coupon_model.Datum> availableCoupons = <coupon_model.Datum>[].obs;

  final RxString selectedInstruction = ''.obs;

  final List<DeliveryInstruction> quickInstructions = [
    DeliveryInstruction(
      id: "leave",
      title: "Leave at Door",
      value: "Leave at Door",
      icon: Icons.door_front_door_outlined,
    ),
    DeliveryInstruction(
      id: "bell",
      title: "Ring Bell",
      value: "Ring Bell",
      icon: Icons.notifications_none,
    ),
    DeliveryInstruction(
      id: "call",
      title: "Call on Arrival",
      value: "Call on Arrival",
      icon: Icons.call_outlined,
    ),
    DeliveryInstruction(
      id: "other",
      title: "Other",
      value: "",
      icon: Icons.more_horiz,
    ),
  ];

  @override
  void onInit() {
    super.onInit();

    logger.i(
        "getting deliveryAddress ==>${_homeController.selectedAddressId.value}");
    // FIXED: Safely sync deliveryAddressId with HomeController
    deliveryAddressId.value = _homeController.selectedAddressId.value;
    _addressIdWorker = ever(_homeController.selectedAddressId, (int? newId) {
      deliveryAddressId.value = newId;
      logger.i('Delivery address ID updated: $newId');
    });
  }

  Future<void> fetchCart() async {
    if (!apiService.storageService.isLoggedIn()) {
      cartItems.clear();
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    try {
      Logger().i(
          "getting deliveryAddress ==>${apiService.storageService.getUserId()}");
      final queryParams = {
        'api_token': apiService.storageService.getUserToken() ?? '',
        'with': 'food;food.restaurant;food.media;extras',
        'search': 'user_id:${apiService.storageService.getUserId() ?? '1321'}',
        'searchFields': 'user_id:=',
        'delivery_address_id': deliveryAddressId.value?.toString() ?? '',
      };

      Logger().i(queryParams);
      final response = await apiService.getCart(queryParams);
      Logger().i("response ==>${response.toString()}");

      if (response != null) {
        final cart = Cart.fromJson(response);
        if (cart.success == true && cart.data != null) {
          final previousItemCount = cartItems.length;
          cartItems.assignAll(cart.data!.items);
          rewardSummary.value = cart.data!.rewardSummary;

          // Track initial cart state on first fetch (when previous count is 0)
          if (previousItemCount == 0) {
            _wasCartInitiallyEmpty = cartItems.isEmpty;
          }

          deliveryAddressText.value =
              cart.data!.deliveryAddressText ?? 'Chennai, Tamil Nadu';
          deliveryAddressType.value = cart.data!.addressType ?? 'Home';
          // deliveryAddressId.value = cart.data!.deliveryAddressId?.toString() ?? '858'; // ADDED: Set deliveryAddressId
          deliveryAddressId.value =
              int.parse(cart.data!.deliveryAddressId ?? '0');
          deliveryDistance.value = cart.data!.deliveryDistance ?? '0';
          final fetchedCharge = cart.data!.porterDeliveryCharge ?? 0.0;
          //  cart.data!.deliveryCharge ?? 0.0;
          deliveryCharge.value = fetchedCharge;
          // baseDeliveryCharge.value = fetchedCharge;
          porterDeliveryCharge.value = cart.data!.porterDeliveryCharge ?? 0.0;
          actualDeliveryCharge.value = cart.data!.actualDeliveryCharge;
          couponAmount.value = cart.data!.coupon?.couponAmount ?? 0.0;
          couponId.value = cart.data!.coupon?.couponId?.toString() ?? '';
          averagePreparationTime.value =
              cart.data!.averagePreparationTime.toString();
          isHrs.value = cart.data!.isHrs ?? 0; // Set is_hrs
          final previousPreOrderTime = selectedPreOrderTime.value;
          deliverySlots.assignAll(cart.data!.deliverySlots);
          deliverySlots.assignAll(cart.data!.deliverySlots.map((slot) {
            return slot.split(' on ')[0]; // Keep only "1:30 PM to 2:00 PM"
          }).toList());
          selectedPreOrderTime.value =
              deliverySlots.contains(previousPreOrderTime)
                  ? previousPreOrderTime
                  : deliverySlots.isNotEmpty
                      ? deliverySlots.first
                      : '';
          enjoy.value = cartItems.isNotEmpty
              ? int.tryParse(cartItems[0].enjoy ?? '1') ?? 1
              : 1;
          await calculateTotals(showCouponAutoRemoveInfo: false);
          rewardsNeedRefresh.value = false;
          logger.i('Cart fetched successfully: ${cartItems.length} items');
          fetchCoupons();

          // Check if delivery address is missing
          if (deliveryAddressId.value == null || deliveryAddressId.value == 0) {
            Future.delayed(const Duration(milliseconds: 300), () {
              _showAddAddressDialog();
            });
          }
        } else {
          logger.e('Cart fetch failed: ${cart.message}');
          if (cart.message != null && cart.message!.trim().isNotEmpty) {
            NotificationHelper.show(
                'Error', cart.message!,
                isError: true);
          }
        }
      } else {
        logger.e('Cart fetch failed: No response');
      }
    } catch (e) {
      logger.e('Error fetching cart: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCoupons() async {
    if (cartItems.isEmpty) return;

    isCouponLoading.value = true;

    availableCoupons.value = (await apiService.getCoupons(
      cartItems.first.food!.restaurant!.id!,
    ))
        .cast<coupon_model.Datum>();

    isCouponLoading.value = false;
  }

  Future<void> updateCartItem(int cartId, int quantity) async {
    try {
      final item = cartItems.firstWhereOrNull((item) => item.id == cartId);
      if (item == null) {
        logger.e('Cart item not found: ID $cartId');
        return;
      }
      final payload = {
        "id": null,
        "quantity": quantity,
        "food_id": item.foodId,
        "user_id": apiService.storageService.getUserId() ?? '1321',
        "extras": [],
        "api_token": apiService.storageService.getUserToken() ?? '',
        "reset": "0",
      };
      final success = await apiService.updateCartItem(cartId, payload);

      if (success) {
        if (quantity == 0) {
          cartItems.removeWhere((item) => item.id == cartId);
          logger.i('Cart item removed: ID $cartId');
        } else {
          item.quantity = quantity;
          logger.i('Cart item updated: ID $cartId, Quantity $quantity');
        }
        cartItems.refresh();
        await calculateTotals(showCouponAutoRemoveInfo: true);
        final returnHome = cartItems.isEmpty && !_wasCartInitiallyEmpty;
        rewardsNeedRefresh.value = true;
        await fetchCart();

        // Navigate to dashboard home if cart becomes empty and was initially not empty
        if (returnHome) {
          _wasCartInitiallyEmpty = true; // Reset flag
          // Navigate to dashboard home after a short delay to allow UI to update
          Future.delayed(const Duration(milliseconds: 300), () {
            try {
              final dashboardController = Get.find<DashboardController>();
              dashboardController.changeIndex(1); // Navigate to home (index 1)
            } catch (e) {
              logger.e('Error navigating to dashboard: $e');
            }
          });
        }
      } else {
        logger.e('Update cart failed');
        NotificationHelper.show('Error', 'Failed to update cart',
            isError: true);
      }
    } catch (e) {
      logger.e('Error updating cart: $e');
      NotificationHelper.show(
          'Error', 'An error occurred while updating the cart',
          isError: true);
    }
  }

  Future<void> removeCartItem(int cartId) async {
    await updateCartItem(cartId, 0);
  }

  Future<void> calculateTotals({bool showCouponAutoRemoveInfo = false}) async {
    subtotal.value = 0.0;
    cartItems.forEach((item) {
      if (item.food != null &&
          item.food!.price != null &&
          item.quantity != null) {
        subtotal.value += item.quantity! * item.food!.price!;
      }
    });

    final restaurant =
        cartItems.isNotEmpty ? cartItems[0].food?.restaurant : null;
    kitchenChargeAmount.value =
        restaurant != null && restaurant.kitchenCharge != null
            ? (subtotal.value + deliveryCharge.value) *
                (restaurant.kitchenCharge! / 100)
            : 0.0;
    taxAmount.value = restaurant != null && restaurant.defaultTax != null
        ? (subtotal.value + deliveryCharge.value) *
            (restaurant.defaultTax! / 100)
        : 0.0;

    // Automatically remove coupon if subtotal drops below 200
    if (couponId.value.isNotEmpty &&
        couponAmount.value > 0 &&
        subtotal.value < 200) {
      logger.i(
          'Coupon removed automatically: Subtotal (${subtotal.value.toStringAsFixed(2)}) is below 200');

      final success = await apiService.removeCartCoupon();
      if (success) {
        couponId.value = '';
        couponAmount.value = 0.0;
        if (showCouponAutoRemoveInfo) {
          NotificationHelper.show(
              'Info', 'Coupon removed: Subtotal must be at least 200');
        }
        logger.i('Coupon removed via API successfully');
      } else {
        logger.e('Failed to remove coupon via API');
        if (showCouponAutoRemoveInfo) {
          NotificationHelper.show('Error', 'Failed to remove coupon',
              isError: true);
        }
      }
    }

    total.value = subtotal.value +
        taxAmount.value +
        kitchenChargeAmount.value +
        porterDeliveryCharge.value -
        couponAmount.value -
        rewardDiscount;
    if (total.value < 0) total.value = 0;
  }

  int get displayTotal => total.value.round();

  void changePreOrderTime(String time) {
    selectedPreOrderTime.value = time;
    logger.i('Selected pre-order time: $time');
  }

  void selectInstruction(DeliveryInstruction instruction) {
    selectedInstruction.value = instruction.id;

    if (instruction.id == "other") {
      deliveryInstructionsController.clear();
      return;
    }

    deliveryInstructionsController.text = instruction.value;
  }

  /// Apply a coupon code to the cart.
  ///
  /// Calls the API then reloads the cart and shows feedback.
  Future<void> applyCouponCode(String code) async {
    if (code.isEmpty) {
      NotificationHelper.show('Error', 'Please enter a coupon code',
          isError: true);
      return;
    }
    if (cartItems.isEmpty) {
      NotificationHelper.show(
          'Error', 'Add items to your cart before applying a coupon',
          isError: true);
      return;
    }

    final kitchenId = cartItems.first.food?.restaurant?.id;
    if (kitchenId == null) {
      NotificationHelper.show(
          'Error', 'Unable to apply coupon: kitchen information is unavailable',
          isError: true);
      return;
    }

    final result = await apiService.applyCoupon(
      kitchenId: kitchenId,
      couponCode: code,
    );
    final bool success = result['success'] == true;
    final String? message = result['message']?.toString();

    if (success) {
      NotificationHelper.show('Success', 'Coupon applied');
      // refresh cart details to update totals/coupon fields
      await fetchCart();
    } else {
      NotificationHelper.show(
        'Error',
        message ?? 'Invalid coupon code',
        isError: true,
      );
    }
  }

  /// Remove any coupon currently applied to the cart.
  Future<void> removeCoupon() async {
    final confirmed = await Get.dialog<bool>(
          AlertDialog(
            title: Text('Remove Coupon'.tr),
            content: Text('Are you sure you want to remove the coupon?'.tr),
            backgroundColor: Colors.white,
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text('Cancel'.tr, style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text(
                  'Yes'.tr,
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    final success = await apiService.removeCartCoupon();
    if (success) {
      NotificationHelper.show('Success', 'Coupon removed');
      couponId.value = '';
      couponAmount.value = 0;

      await fetchCart();
      await fetchCoupons();
    } else {
      NotificationHelper.show('Error', 'Failed to remove coupon',
          isError: true);
    }
  }

  // Initiate payment
  Future<void> initiatePayment(BuildContext context) async {
    if (isUpdatingRewards.value ||
        isLoading.value ||
        rewardsNeedRefresh.value) {
      _showFailurePopup(context, null,
          message: 'Refresh your cart before proceeding to payment.');
      return;
    }

    if (cartItems.isEmpty) {
      _showFailurePopup(context, null, message: 'Your cart is empty');
      return;
    }

    // if (deliveryAddressId.value == null || deliveryAddressId.value == 0) {
    //   Get.snackbar('Error', 'Please add or select a delivery address with type');
    //   return;
    // }

    final payload = {
      "payment": {
        "method": "Cashfree",
      },
      "enjoy": _homeController.currentTabIndex.value == 0 ? "1" : "2",
      "day_duration": _homeController.currentTabIndex.value == 1
          ? (_homeController.selectedDay.value == 'Today' ? "1" : "2")
          : null,
      "food_category_type":
          cartItems.isNotEmpty && cartItems[0].categoryId != null
              ? cartItems[0].categoryId
              : "7",
      "user_id": apiService.storageService.getUserId() ?? "1321",
      "order_status_id": 1,
      "tax": cartItems.isNotEmpty &&
              cartItems[0].food?.restaurant?.defaultTax != null
          ? cartItems[0].food!.restaurant!.defaultTax
          : 5.0,
      "kitchen_charge_amount": kitchenChargeAmount.value.toStringAsFixed(1),
      "delivery_address_id": deliveryAddressId.value.toString(),
      "coupon_id": cartItems.isNotEmpty && couponId.value.isNotEmpty
          ? couponId.value
          : "0",
      "delivery_fee": deliveryCharge.value,
      "hint": deliveryInstructionsController.text.isNotEmpty
          ? deliveryInstructionsController.text
          : "",
      "foods": cartItems
          .map((item) => {
                "price": item.food?.price?.toStringAsFixed(1) ?? "0.0",
                "quantity": item.quantity?.toStringAsFixed(1) ?? "0.0",
                "food_id": item.foodId?.toString() ?? "0",
                "order_date": DateFormat('yyyy-MM-dd')
                    .format(DateTime.now().add(Duration(days: 1))),
              })
          .toList(),
      "restaurant_id":
          cartItems.isNotEmpty && cartItems[0].food?.restaurant?.id != null
              ? cartItems[0].food!.restaurant!.id.toString()
              : "107",
      "delivery_dinein": 1,
      "delivery_slot": enjoy.value == 2 ? selectedPreOrderTime.value : null,
      "porter_delivery_charge": porterDeliveryCharge.value.toStringAsFixed(1),
    };

    try {
      // final orderId = await apiService.createOrder(payload, handlePaymentErrors: true);
      // if (orderId == null) {
      //   logger.e('Failed to create order');
      //   Get.snackbar('Error', 'Failed to create order');
      //   _showFailurePopup(context, () => initiatePayment(context));
      //   return;
      // }
      // logger.i('Order created successfully: ID $orderId');
      final orderResponse =
          await apiService.createOrder(payload, handlePaymentErrors: true);
      if (orderResponse['success'] != true ||
          orderResponse['orderId'] == null) {
        logger.e('Failed to create order: ${orderResponse['message']}');
        _showFailurePopup(context, () => initiatePayment(context),
            message: orderResponse['message']?.toString() ??
                'Failed to create order');
        // _showFailurePopup(context, () => initiatePayment(context));
        return;
      }
      final orderId = orderResponse['orderId'];
      final cashfreePayload = {
        "order_amount": total.value.round(),
        "order_id": orderId,
        "order_currency": "INR",
        "customer_details": {
          "customer_id":
              apiService.storageService.getUserId()?.toString() ?? "1321",
          "customer_name":
              apiService.storageService.getUserProfile()?["user_name"] ??
                  "Unknown",
          "customer_email":
              apiService.storageService.getUserProfile()?["user_email"] ??
                  "user@example.com",
          "customer_phone": apiService.storageService
                  .getUserProfile()?["user_mobile_number"] ??
              "1234567890",
        },
        "order_meta": {
          "notify_url": "https://test.cashfree.com",
          "return_url": "https://eatathome.in/payment-callback",
        },
        "order_note": orderId,
      };

      final sessionResponse = await apiService
          .createCashfreeSession(cashfreePayload, handlePaymentErrors: true);
      if (sessionResponse == null ||
          sessionResponse['payment_session_id'] == null) {
        logger.e('Failed to create Cashfree session');
        _showFailurePopup(context, () => initiatePayment(context),
            message: sessionResponse?['message']?.toString() ??
                'Failed to create payment session');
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
          logger.i('Cashfree payment verified for order: $orderId');
          _verifyOrderStatus(context, orderId);
        },
        (error, String orderId) {
          logger.e(
              'Cashfree payment error: ${error.getMessage()} for order: $orderId');
          _showFailurePopup(context, () => initiatePayment(context),
              message: error.getMessage());
        },
      );

      try {
        await cfPaymentGatewayService.doPayment(cfDropCheckoutPayment);
      } on CFException catch (e) {
        logger.e('Cashfree payment exception: ${e.message}');
        _showFailurePopup(context, () => initiatePayment(context),
            message: e.message);
      }
    } catch (e) {
      logger.e('Error initiating payment: $e');
      _showFailurePopup(context, () => initiatePayment(context),
          message: ApiService.getErrorMessage(e));
    }
  }

  // ADDED: Verify order status after payment
  Future<void> _verifyOrderStatus(BuildContext context, String orderId) async {
    try {
      // Assume apiService.verifyOrderStatus returns { "order_status": "PAID" } or similar
      // final statusResponse = await apiService.verifyOrderStatus(orderId);
      // if (statusResponse != null && statusResponse['order_status'] == 'PAID') {
      final updatePayload = {
        'id': orderId,
        'payment_id': orderId,
        'method': 'Cashfree',
      };
      final updateSuccess = await apiService.updateOrderPayment(updatePayload,
          handlePaymentErrors: true);
      if (updateSuccess) {
        final cartCleared = await apiService.removeAllCartItems();
        _clearLocalCart();
        _showSuccessPopup(context);
        if (!cartCleared) {
          logger.e(
              'Order $orderId was paid, but the server cart was not cleared');
          NotificationHelper.show(
            'Cart could not be refreshed',
            'Your order was placed, but some items may still appear in your cart.',
            isError: true,
          );
        }
      } else {
        logger.e('Failed to update order payment for order: $orderId');
        _showFailurePopup(context, () => _verifyOrderStatus(context, orderId),
            message:
                'Unable to confirm payment status. Please retry verification.');
      }
      // } else {
      //   logger.e('Order verification failed for order: $orderId');
      //   _showFailurePopup(context, () => initiatePayment(context));
      // }
    } catch (e) {
      logger.e('Error verifying order status: $e');
      _showFailurePopup(context, () => _verifyOrderStatus(context, orderId),
          message: ApiService.getErrorMessage(e));
    }
  }

  void _clearLocalCart() {
    cartItems.clear();
    couponId.value = '';
    couponAmount.value = 0;
    rewardSummary.value = null;
    rewardsNeedRefresh.value = false;
    subtotal.value = 0;
    taxAmount.value = 0;
    kitchenChargeAmount.value = 0;
    total.value = 0;
    _wasCartInitiallyEmpty = true;
  }

  Future<void> notifyCartUpdate() async {
    cartItems.refresh();
    await calculateTotals();
    logger.i('Cart updated, notifying listeners');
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
              'Your order has been placed successfully.',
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

  bool _paymentErrorVisible = false;
  Future<void> _showFailurePopup(BuildContext context, VoidCallback? onRetry,
      {String? message}) async {
    if (!context.mounted || _paymentErrorVisible) return;
    _paymentErrorVisible = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => PaymentErrorDialog(
          message: message?.trim().isNotEmpty == true
              ? message!
              : 'Payment could not be completed. Please try again.',
          onRetry: onRetry == null
              ? null
              : () {
                  _paymentErrorVisible = false;
                  onRetry();
                },
        ),
      );
    } finally {
      _paymentErrorVisible = false;
    }
  }

  /// Show dialog to prompt user to add a delivery address
  void _showAddAddressDialog() {
    // Get the current context from a global navigator state
    // Using Get.context to access the current context
    final BuildContext? context = Get.context;
    if (context == null) {
      logger.w('Cannot show address dialog: no context available');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delivery Address',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'Please add a delivery address to proceed',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Show address selection modal
              _showAddressSelectionModal(context);
            },
            child: Text(
              'OK',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Show address selection modal and reload cart after selection
  void _showAddressSelectionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddressSelectionModal(),
    ).then((_) {
      // Reload cart after address is selected
      Future.delayed(const Duration(milliseconds: 500), () {
        fetchCart();
      });
    });
  }

  String get deliveryLocality {
    if (deliveryAddressText.value.isEmpty) return "Location";

    final parts = deliveryAddressText.value.split(',');

    if (parts.length >= 3) {
      return parts[2].trim();
    }

    if (parts.length >= 2) {
      return parts[1].trim();
    }

    return deliveryAddressText.value;
  }

  @override
  void onClose() {
    _addressIdWorker?.dispose();
    // deliveryInstructionsController.dispose();
    super.onClose();
  }
}

class DeliveryInstruction {
  final String id;
  final String title;
  final String value;
  final IconData icon;

  const DeliveryInstruction({
    required this.id,
    required this.title,
    required this.value,
    required this.icon,
  });
}
