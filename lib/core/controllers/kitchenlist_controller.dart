import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

import '../data/models/kitchenList_model.dart';
import '../data/services/api_service.dart';
import '../data/services/location_service.dart';
import 'home_controller.dart';
import '../utils/notification_helper.dart';

class KitchenListController extends GetxController {
  var kitchens = <Datum>[].obs;
  var isLoading = true.obs;
  var page = 0.obs;
  var limit = 12.obs;
  var hasMore = true.obs;
  ScrollController scrollController = ScrollController();
  final logger = Logger();
  final LocationService _locationService = Get.find<LocationService>();
  final ApiService _apiService = Get.find<ApiService>(); //HomeController
  final HomeController _homeController = Get.find<HomeController>();

  @override
  void onInit() {
    super.onInit();
    fetchKitchens();
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.offset >= scrollController.position.maxScrollExtent &&
        !scrollController.position.outOfRange &&
        !isLoading.value &&
        hasMore.value) {
      fetchKitchens();
    }
  }

  Future<void> fetchKitchens() async {
    if (!hasMore.value) return;
    isLoading.value = true;

    try {
      // Replace with actual lat/lon values (e.g., from location service or arguments)
      double myLat =
          _locationService.currentPosition.value?.latitude ?? 13.084955;
      ;
      double myLon =
          _locationService.currentPosition.value?.longitude ?? 80.2101333;
      double areaLat =
          _homeController.selectedAddress.value?['latitude'] ?? myLat;
      double areaLon =
          _homeController.selectedAddress.value?['longitude'] ?? myLon;
      bool isVegRestaurant = _homeController.toggleValue.value &&
          _homeController.vegPreference.value == 2; // Based on URL example
      bool isVegAllRestaurants = _homeController.toggleValue.value &&
          _homeController.vegPreference.value == 1;
      int enjoy = _homeController.currentTabIndex.value == 0 ? 1 : 2;
      // String deliveryDate =
      //     '2025-08-14'; // Using current date as per system info
      int numberOfPerson = 0;
      final dayDuration = _homeController.currentTabIndex.value == 1
          ? (_homeController.selectedDay.value == 'Today' ? 1 : 2)
          : null;
      // Set DeliveryDate based on dayDuration
      String? deliveryDate;
      if (dayDuration != null) {
        final now = DateTime.now();
        if (dayDuration == 1) {
          deliveryDate = DateFormat('yyyy-MM-dd').format(now); // Today
        } else if (dayDuration == 2) {
          deliveryDate = DateFormat('yyyy-MM-dd')
              .format(now.add(Duration(days: 1))); // Tomorrow
        }
      }

      final response = await _apiService.getKitchenList(
        myLat: myLat,
        myLon: myLon,
        areaLat: areaLat,
        areaLon: areaLon,
        enjoy: enjoy,
        isVegRestaurant: isVegRestaurant,
        isVegAllRestaurants: isVegAllRestaurants,
        limit: limit.value,
        offset: page.value * limit.value,
        deliveryDate: deliveryDate,
        numberOfPerson: numberOfPerson,
        dayDuration: dayDuration,
      );

      var newKitchens = response.data;

      // Filter out closed kitchens
      var openKitchens =
          newKitchens.where((kitchen) => kitchen.closed != "1").toList();

      kitchens.addAll(openKitchens);
      if (newKitchens.length < limit.value) {
        hasMore.value = false;
      }
      page.value++;
    } catch (e) {
      NotificationHelper.show('Error', ApiService.getErrorMessage(e));
      logger.e("Error==>$e");
    } finally {
      isLoading.value = false;
    }
  }
}
