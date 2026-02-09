import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../../../core/data/services/api_service.dart';
import '../../../core/data/models/orderlist_model.dart';

class MyOrdersController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final Logger logger = Logger();
  final RxList<Datum> orders = <Datum>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxInt offset = 0.obs;
  final RxBool hasMoreOrders = true.obs;
  final ScrollController scrollController = ScrollController();
  final int limit = 6;

  @override
  void onInit() {
    super.onInit();
    // ADDED: Listen for scroll to load more orders
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore.value &&
          hasMoreOrders.value) {
        fetchMoreOrders();
      }
    });
    // Fetch orders when controller is initialized
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    offset.value = 0;
    hasMoreOrders.value = true;
    orders.clear();

    try {
      final userId = _apiService.storageService.getUserId() ?? 391;
      final response = await _apiService.getOrders(
        userId: userId,
        apiToken: _apiService.storageService.getUserToken() ?? '',
        limit: limit,
        offset: offset.value,
      );

      if (response.success == true && response.data != null) {
        orders.assignAll(response.data!);
        hasMoreOrders.value = response.data!.length == limit;
      } else {
        hasMoreOrders.value = false;
        Get.snackbar('Info', response.message ?? 'No orders found');
      }
    } catch (e) {
      logger.e('Error: $e');
      Get.snackbar('Error', 'Failed to load orders');
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> fetchOrders() async {
  //   isLoading.value = true;
  //   offset.value = 0;
  //   hasMoreOrders.value = true;
  //   orders.clear();
  //   try {
  //     final userId = _apiService.storageService.getUserId() ?? 391;
  //     final response = await _apiService.getOrders(
  //       userId: userId,
  //       apiToken: _apiService.storageService.getUserToken() ?? '',
  //       limit: limit,
  //       offset: offset.value,
  //     );
  //     if (response.success == true && response.data != null) {
  //       orders.assignAll(response.data!);
  //       hasMoreOrders.value = response.data!.length == limit;
  //       logger.i('Fetched ${orders.length} orders for user ID: $userId, offset: ${offset.value}');
  //     } else {
  //       logger.e('Failed to fetch orders: ${response.message}');
  //       Get.snackbar('Error', response.message ?? 'Failed to fetch orders');
  //     }
  //   } catch (e) {
  //     logger.e('Error fetching orders: $e');
  //     Get.snackbar('Error', 'Failed to fetch orders: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void> fetchMoreOrders() async {
    if (!hasMoreOrders.value || isLoadingMore.value) return;

    isLoadingMore.value = true;
    offset.value += limit;

    try {
      final userId = _apiService.storageService.getUserId() ?? 391;
      final response = await _apiService.getOrders(
        userId: userId,
        apiToken: _apiService.storageService.getUserToken() ?? '',
        limit: limit,
        offset: offset.value,
      );

      if (response.success == true &&
          response.data != null &&
          response.data!.isNotEmpty) {
        orders.addAll(response.data!);
        hasMoreOrders.value = response.data!.length == limit;
        logger.i(
            'Loaded ${response.data!.length} more orders. Total: ${orders.length}');
      } else {
        // NO MORE DATA
        hasMoreOrders.value = false;
        logger.i('No more orders. Message: ${response.message}');
      }
    } catch (e) {
      logger.e('Error loading more: $e');
      hasMoreOrders.value = false;
    } finally {
      isLoadingMore.value = false;
    }
  }

  // Future<void> fetchMoreOrders() async {
  //   if (!hasMoreOrders.value || isLoadingMore.value) return;
  //   isLoadingMore.value = true;
  //   offset.value += limit;
  //   try {
  //     final userId = _apiService.storageService.getUserId() ?? 391;
  //     final response = await _apiService.getOrders(
  //       userId: userId,
  //       apiToken: _apiService.storageService.getUserToken() ?? '',
  //       limit: limit,
  //       offset: offset.value,
  //     );
  //     if (response.success == true && response.data != null) {
  //       orders.addAll(response.data!);
  //       hasMoreOrders.value = response.data!.length == limit;
  //       logger.i('Fetched ${response.data!.length} more orders, offset: ${offset.value}, total: ${orders.length}');
  //     } else {
  //       logger.e('Failed to fetch more orders: ${response.message}');
  //       Get.snackbar('Error', response.message ?? 'Failed to fetch more orders');
  //       hasMoreOrders.value = false;
  //     }
  //   } catch (e) {
  //     logger.e('Error fetching more orders: $e');
  //     Get.snackbar('Error', 'Failed to fetch more orders: $e');
  //     hasMoreOrders.value = false;
  //   } finally {
  //     isLoadingMore.value = false;
  //   }
  // }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
