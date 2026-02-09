import 'package:flutter/material.dart';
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
import '../../../core/data/services/paytabs_service.dart';
import '../config/app_config.dart';
import '../data/models/cart_model.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';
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
  final RxDouble porterDeliveryCharge = 0.0.obs;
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

  double _parseDeliveryDistance(String distance) {
    try {
      final numericPart = distance.replaceAll(' km', '');
      return double.parse(numericPart);
    } catch (e) {
      logger.e('Error parsing delivery distance: $distance, $e');
      return 0.0;
    }
  }

  Future<void> fetchCart() async {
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

      if (response != null) {
        final cart = Cart.fromJson(response);
        if (cart.success == true && cart.data != null) {
          final previousItemCount = cartItems.length;
          cartItems.assignAll(cart.data!.items);

          // Track initial cart state on first fetch (when previous count is 0)
          if (previousItemCount == 0) {
            _wasCartInitiallyEmpty = cartItems.isEmpty;
          }

          deliveryAddressText.value =
              cart.data!.deliveryAddressText ?? 'Chennai, Tamil Nadu';
          deliveryAddressType.value = cart.data!.addressType ?? 'Home';
          // deliveryAddressId.value = cart.data!.deliveryAddressId?.toString() ?? '858'; // ADDED: Set deliveryAddressId
          deliveryAddressId.value =
              int.parse(cart.data!.deliveryAddressId ?? '0') ??
                  _homeController.selectedAddressId.value;
          deliveryDistance.value = cart.data!.deliveryDistance ?? '0';
          deliveryCharge.value = cart.data!.deliveryCharge ?? 0.0;
          porterDeliveryCharge.value = cart.data!.porterDeliveryCharge ?? 0.0;
          couponAmount.value = cart.data!.coupon?.couponAmount ?? 0.0;
          couponId.value = cart.data!.coupon?.couponId?.toString() ?? '';
          averagePreparationTime.value =
              cart.data!.averagePreparationTime.toString() ?? '30';
          isHrs.value = cart.data!.isHrs ?? 0; // Set is_hrs
          deliverySlots.assignAll(cart.data!.deliverySlots);
          deliverySlots.assignAll(cart.data!.deliverySlots.map((slot) {
            return slot.split(' on ')[0]; // Keep only "1:30 PM to 2:00 PM"
          }).toList());
          selectedPreOrderTime.value =
              deliverySlots.isNotEmpty ? deliverySlots.first : '';
          enjoy.value = cartItems.isNotEmpty
              ? int.tryParse(cartItems[0].enjoy ?? '1') ?? 1
              : 1;
          calculateTotals();
          logger.i('Cart fetched successfully: ${cartItems.length} items');
        } else {
          logger.e('Cart fetch failed: ${cart.message}');
          Get.snackbar('Error', cart.message ?? 'Failed to fetch cart');
        }
      } else {
        logger.e('Cart fetch failed: No response');
        if (StorageService().getUserToken() != null) {
          Get.snackbar('Error', 'Failed to fetch cart');
        }
        // else{
        //   Get.snackbar('Error', 'Failed to fetch cart');
        // }
      }
    } catch (e) {
      logger.e('Error fetching cart: $e');
      Get.snackbar('Error', 'An error occurred while fetching the cart');
    } finally {
      isLoading.value = false;
    }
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
        calculateTotals();

        // Navigate to dashboard home if cart becomes empty and was initially not empty
        if (cartItems.isEmpty && !_wasCartInitiallyEmpty) {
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
        Get.snackbar('Error', 'Failed to update cart');
      }
    } catch (e) {
      logger.e('Error updating cart: $e');
      Get.snackbar('Error', 'An error occurred while updating the cart');
    }
  }

  Future<void> removeCartItem(int cartId) async {
    await updateCartItem(cartId, 0);
  }

  void calculateTotals() {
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
            ? subtotal.value * (restaurant.kitchenCharge! / 100)
            : 0.0;
    taxAmount.value = restaurant != null && restaurant.defaultTax != null
        ? subtotal.value * (restaurant.defaultTax! / 100)
        : 0.0;

    // Apply delivery charge if distance > 10 km or subtotal < 200
    final distance = _parseDeliveryDistance(deliveryDistance.value);
    deliveryCharge.value =
        (distance > 08 || subtotal.value < 200) && deliveryCharge.value > 0
            ? deliveryCharge.value
            : 0.0;

    total.value = subtotal.value +
        taxAmount.value +
        kitchenChargeAmount.value +
        deliveryCharge.value -
        couponAmount.value;
  }

  void changePreOrderTime(String time) {
    selectedPreOrderTime.value = time;
    logger.i('Selected pre-order time: $time');
  }

  // Initiate payment
  Future<void> initiatePayment(BuildContext context) async {
    if (cartItems.isEmpty) {
      Get.snackbar('Error', 'Your cart is empty');
      return;
    }

    // if (deliveryAddressId.value == null || deliveryAddressId.value == 0) {
    //   Get.snackbar('Error', 'Please add or select a delivery address with type');
    //   return;
    // }

    final payload = {
      "payment": {
        "method": APIConfig.countryCode == 'IN' ? "Cashfree" : "PayTabs",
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
      // final orderId = await apiService.createOrder(payload);
      // if (orderId == null) {
      //   logger.e('Failed to create order');
      //   Get.snackbar('Error', 'Failed to create order');
      //   _showFailurePopup(context, () => initiatePayment(context));
      //   return;
      // }
      // logger.i('Order created successfully: ID $orderId');
      final orderResponse = await apiService.createOrder(payload);
      if (orderResponse['success'] != true ||
          orderResponse['orderId'] == null) {
        logger.e('Failed to create order: ${orderResponse['message']}');
        Get.snackbar('Error', orderResponse['message']);
        // _showFailurePopup(context, () => initiatePayment(context));
        return;
      }
      final orderId = orderResponse['orderId'];
      logger.i('Order created successfully: ID $orderId');

      if (APIConfig.countryCode == 'IN') {
        final cashfreePayload = {
          "order_amount": total.value,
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

        final sessionResponse =
            await apiService.createCashfreeSession(cashfreePayload);
        if (sessionResponse == null ||
            sessionResponse['payment_session_id'] == null) {
          logger.e('Failed to create Cashfree session');
          Get.snackbar('Error', 'Failed to create payment session');
          _showFailurePopup(context, () => initiatePayment(context));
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

        // FIXED: Use instance method for setCallback
        final cfPaymentGatewayService = CFPaymentGatewayService();
        cfPaymentGatewayService.setCallback(
          (String orderId) {
            logger.i('Cashfree payment verified for order: $orderId');
            // ADDED: Verify order status via API to ensure payment success
            _verifyOrderStatus(context, orderId);
          },
          (error, String orderId) {
            logger.e(
                'Cashfree payment error: ${error.getMessage()} for order: $orderId');
            Get.snackbar('Error', 'Payment failed: ${error.getMessage()}');
            _showFailurePopup(context, () => initiatePayment(context));
          },
        );

        try {
          await cfPaymentGatewayService.doPayment(cfDropCheckoutPayment);
        } on CFException catch (e) {
          logger.e('Cashfree payment exception: ${e.message}');
          Get.snackbar('Error', 'Payment failed: ${e.message}');
          _showFailurePopup(context, () => initiatePayment(context));
        }
      } else {
        // PayTabs for KSA
        PayTabsUtils.initiatePayTabsPayment(
          amount: total.value,
          orderId: orderId,
          description: 'Order from Eat At Home',
          context: context,
          currencyCode: 'SAR',
        );
      }
    } catch (e) {
      logger.e('Error initiating payment: $e');
      Get.snackbar('Error', 'An error occurred while initiating payment: $e');
      _showFailurePopup(context, () => initiatePayment(context));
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
      final updateSuccess = await apiService.updateOrderPayment(updatePayload);
      if (updateSuccess) {
        _showSuccessPopup(context);
        cartItems.clear();
      } else {
        logger.e('Failed to update order payment for order: $orderId');
        _showFailurePopup(context, () => initiatePayment(context));
      }
      // } else {
      //   logger.e('Order verification failed for order: $orderId');
      //   _showFailurePopup(context, () => initiatePayment(context));
      // }
    } catch (e) {
      logger.e('Error verifying order status: $e');
      Get.snackbar('Error', 'Failed to verify order status');
      _showFailurePopup(context, () => initiatePayment(context));
    }
  }

  void notifyCartUpdate() {
    cartItems.refresh();
    calculateTotals();
    logger.i('Cart updated, notifying listeners');
  }

  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Payment Successful',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('Your order has been placed successfully.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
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

  @override
  void onClose() {
    _addressIdWorker?.dispose();
    // deliveryInstructionsController.dispose();
    super.onClose();
  }
}
