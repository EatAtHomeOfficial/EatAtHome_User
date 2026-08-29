import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/web.dart';
import '../data/models/currentOrders_model.dart' as current_orders;
import '../data/models/ordersStatus_model.dart' as order_status;
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';

class OrderStatusController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageService _storageService = Get.find<StorageService>();
  final Logger _logger = Logger();

  // Observable lists
  final RxList<current_orders.Datum> orders = <current_orders.Datum>[].obs;
  final RxList<order_status.Datum> orderStatusList = <order_status.Datum>[].obs;

  // Loading states
  final RxBool isLoadingOrders = false.obs;
  final RxBool isLoadingStatuses = false.obs;

  // Stream subscription
  StreamSubscription<order_status.Datum>? _orderStatusSubscription;

  @override
  void onInit() {
    super.onInit();
    // Only fetch if user is logged in
    if (_storageService.isLoggedIn()) {
      fetchOrders();
      listenForOrderStatus();
    } else {
      _logger.i("User not logged in, skipping order status fetch");
    }
  }

  @override
  void onClose() {
    _orderStatusSubscription?.cancel();
    super.onClose();
  }

  // Fetch current orders
  Future<void> fetchOrders() async {
    // Check if user is logged in before fetching
    if (!_storageService.isLoggedIn()) {
      _logger.i("User not logged in, skipping order fetch");
      orders.clear();
      return;
    }

    try {
      isLoadingOrders.value = true;
      _logger.i("Fetching current orders");

      final response = await _apiService.getCurrentOrders();

      if (response != null &&
          response.success == true &&
          response.data != null) {
        orders.value = response.data!;
        _logger.i("Fetched ${orders.length} current orders");
      } else {
        orders.clear();
        _logger.w("No current orders found or request failed");
      }
    } catch (e) {
      _logger.e("Error fetching orders: $e");
      orders.clear();
    } finally {
      isLoadingOrders.value = false;
    }
  }

  // Listen for order status stream
  void listenForOrderStatus() async {
    // Check if user is logged in before starting stream
    if (!_storageService.isLoggedIn()) {
      _logger.i("User not logged in, skipping order status stream");
      orderStatusList.clear();
      return;
    }

    try {
      isLoadingStatuses.value = true;
      _logger.i("Starting order status stream listener");

      final stream = await _apiService.getOrderStatusStream();

      _orderStatusSubscription = stream.listen(
        (order_status.Datum orderStatus) {
          // Check if status already exists, if not add it
          final exists = orderStatusList.any(
            (status) => status.id == orderStatus.id,
          );

          if (!exists) {
            orderStatusList.add(orderStatus);
            _logger.i(
                "New order status received: ${orderStatus.status} (ID: ${orderStatus.id})");
          } else {
            // Update existing status
            final index = orderStatusList.indexWhere(
              (status) => status.id == orderStatus.id,
            );
            if (index != -1) {
              orderStatusList[index] = orderStatus;
              _logger.i(
                  "Order status updated: ${orderStatus.status} (ID: ${orderStatus.id})");
            }
          }
        },
        onError: (error) {
          _logger.e("Order status stream error: $error");
          isLoadingStatuses.value = false;
        },
        onDone: () {
          _logger.i("Order status stream completed");
          isLoadingStatuses.value = false;
        },
        cancelOnError: false,
      );

      // Set loading to false after stream starts
      isLoadingStatuses.value = false;
    } catch (e) {
      _logger.e("Error starting order status stream: $e");
      isLoadingStatuses.value = false;
    }
  }

  // Fetch order statuses (one-time fetch - kept for backward compatibility)
  Future<void> fetchOrderStatuses() async {
    // Check if user is logged in before fetching
    if (!_storageService.isLoggedIn()) {
      _logger.i("User not logged in, skipping order status fetch");
      orderStatusList.clear();
      return;
    }

    try {
      isLoadingStatuses.value = true;
      _logger.i("Fetching order statuses (one-time)");

      final response = await _apiService.getOrderStatuses();

      if (response != null &&
          response.success == true &&
          response.data != null) {
        orderStatusList.value = response.data!;
        _logger.i("Fetched ${orderStatusList.length} order statuses");
      } else {
        _logger.w("No order statuses found or request failed");
      }
    } catch (e) {
      _logger.e("Error fetching order statuses: $e");
    } finally {
      isLoadingStatuses.value = false;
    }
  }

  // Get status name by ID
  String? getStatusNameById(int? statusId) {
    if (statusId == null) return null;

    try {
      final status = orderStatusList.firstWhereOrNull(
        (status) => status.id == statusId,
      );
      return status?.status;
    } catch (e) {
      _logger.e("Error getting status name by ID: $e");
      return null;
    }
  }

  // Close order (remove from list)
  void closeOrder() {
    orders.clear();
    _logger.i("Orders cleared");
  }

  // Clear all data when user logs out
  void clearData() {
    orders.clear();
    orderStatusList.clear();
    _orderStatusSubscription?.cancel();
    _orderStatusSubscription = null;
    _logger.i("Order status data cleared");
  }

  // Refresh data if user is logged in
  void refreshData() {
    if (_storageService.isLoggedIn()) {
      fetchOrders();
      // Restart stream if not already listening
      if (_orderStatusSubscription == null) {
        listenForOrderStatus();
      }
    } else {
      clearData();
    }
  }

  // Get latest order
  current_orders.Datum? get latestOrder {
    if (orders.isEmpty) return null;
    return orders.first;
  }

  // Check if there are active orders
  bool get hasActiveOrders => orders.isNotEmpty;
}
