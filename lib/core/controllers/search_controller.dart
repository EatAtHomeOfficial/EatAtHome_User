import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../controllers/home_controller.dart';
import '../data/models/search_model.dart';
import '../data/services/api_service.dart';
import '../utils/notification_helper.dart';

class SearchControllers extends GetxController
    with GetTickerProviderStateMixin {
  final ApiService apiService = Get.find<ApiService>();
  final HomeController homeController = Get.find<HomeController>();
  final Logger logger = Logger();

  Timer? _searchDebounce;
  int _searchGeneration = 0;

  var searchQuery = ''.obs;
  var isLoading = false.obs;
  var kitchens = <Kitchen>[].obs;
  var foods = <String, List<Food>>{}.obs;
  var filteredKitchens = <Kitchen>[].obs;
  var filteredFoods = <Food>[].obs;
  var selectedTabIndex = 0.obs;
  var selectedFoodTabIndex = 0.obs;
  late TabController tabController;
  late TabController foodTabController;
  final List<String> foodCategories = [
    '8',
    '9',
    '7',
    '10'
  ]; // Breakfast, Lunch, Snacks, Dinner
  final Map<String, String> foodTabMap = {
    '8': 'Breakfast',
    '9': 'Lunch',
    '7': 'Snacks',
    '10': 'Dinner',
  };

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    foodTabController =
        TabController(length: foodCategories.length, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        selectedTabIndex.value = tabController.index;
        // Only update filtered items, don't trigger new search
        updateFilteredItems();
        logger.i(
            'Main tab changed to: ${selectedTabIndex.value}, searchQuery: ${searchQuery.value}');
      }
    });
    foodTabController.addListener(() {
      if (!foodTabController.indexIsChanging) {
        selectedFoodTabIndex.value = foodTabController.index;
        updateFilteredFoods();
        // logger.i('Food tab changed to: ${foodCategories[selectedFoodTabIndex.value]} (${foodTabMap[foodCategories[selectedFoodTabIndex.value]]})');
      }
    });
  }

  void search(String query) {
    _searchDebounce?.cancel();
    final generation = ++_searchGeneration;
    query = query.trim();
    searchQuery.value = query;
    if (query.isEmpty) {
      isLoading.value = false;
      kitchens.clear();
      foods.clear();
      filteredKitchens.clear();
      filteredFoods.clear();
      return;
    }
    isLoading.value = true;
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(query, generation);
    });
  }

  Future<void> _performSearch(String query, int generation) async {
    if (query.isEmpty) {
      kitchens.clear();
      foods.clear();
      filteredKitchens.clear();
      filteredFoods.clear();
      logger.i('Cleared all data due to empty search query');
      return;
    }

    isLoading.value = true;
    try {
      // Always use enjoy=1 for search (as per Postman example)
      final params = {
        'search': query,
        'limit': '50',
        'enjoy': homeController.currentTabIndex.value == 0 ? '1' : '2',
        if (homeController.currentTabIndex.value == 1)
          'day_duration':
              homeController.selectedDay.value == 'Today' ? '1' : '2',
      };

      logger.d('Search params: $params');
      logger.d('Current tab index: ${selectedTabIndex.value}');

      final response = await apiService.searchKitchens(params);
      if (isClosed || generation != _searchGeneration) return;

      if (response != null && response.success!) {
        // Always fetch both kitchens and foods from API
        kitchens.value = response.data?.kitchens ?? [];

        // Clear and use foods map directly from API response
        // The API already groups foods by category keys (8, 9, 7, 10)
        foods.clear();

        if (response.data?.foods != null) {
          // Use the foods map directly from API - it's already grouped by category
          for (var entry in response.data!.foods!.entries) {
            final categoryKey = entry.key;
            final foodList = entry.value;

            // Remove duplicates within each category based on food ID
            final uniqueFoods = <int, Food>{};
            for (var food in foodList) {
              if (food.id != null) {
                uniqueFoods[food.id!] = food;
              }
            }

            // Only add categories that are in our foodTabMap
            if (foodTabMap.containsKey(categoryKey)) {
              foods[categoryKey] = uniqueFoods.values.toList();
              logger.d(
                  'Added ${uniqueFoods.length} foods to category $categoryKey (${foodTabMap[categoryKey]})');
            } else {
              logger.w('Skipping category $categoryKey - not in foodTabMap');
            }
          }
        }

        logger.d(
            'Search results - Kitchens: ${kitchens.length}, Foods by category: ${foods.map((key, value) => MapEntry(key, value.length))}');

        // Update filtered items based on current tab
        updateFilteredItems();
      } else {
        NotificationHelper.show('Error', 'Failed to fetch search results');
        logger.e(
            'Failed to fetch search results: Response is null or not successful');
        kitchens.clear();
        foods.clear();
        filteredKitchens.clear();
        filteredFoods.clear();
      }
    } catch (e) {
      if (isClosed || generation != _searchGeneration) return;
      NotificationHelper.show('Error', ApiService.getErrorMessage(e));
      logger.e('Error fetching search results: $e');
      kitchens.clear();
      foods.clear();
      filteredKitchens.clear();
      filteredFoods.clear();
    } finally {
      if (!isClosed && generation == _searchGeneration) {
        isLoading.value = false;
      }
    }
  }

  void updateFilteredItems() {
    if (selectedTabIndex.value == 0) {
      // Kitchen tab - only show kitchens (keep foods data intact)
      filteredKitchens.value = List.from(kitchens);
      // Don't clear filteredFoods, just don't show them in UI
      logger.d(
          'Kitchen tab: Showing ${filteredKitchens.length} kitchens, foods data preserved: ${foods.length} categories');
    } else {
      // Foods tab - only show foods (keep kitchens data intact)
      // Don't clear filteredKitchens, just don't show them in UI
      updateFilteredFoods();
      logger.d(
          'Foods tab: Showing ${filteredFoods.length} foods, kitchens data preserved: ${kitchens.length}');
    }
  }

  void updateFilteredFoods() {
    logger.d(
        'Updating filtered foods: selectedFoodTabIndex=${selectedFoodTabIndex.value}, category=${foodCategories[selectedFoodTabIndex.value]}');
    if (selectedFoodTabIndex.value < foodCategories.length) {
      final categoryId = foodCategories[selectedFoodTabIndex.value];
      filteredFoods.value = foods[categoryId] ?? [];
      logger.d(
          'Filtered foods for ${foodTabMap[categoryId]}: ${filteredFoods.map((food) => food.name).toList()}');
    } else {
      filteredFoods.clear();
      logger.d('Cleared filtered foods due to invalid tab index');
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    ++_searchGeneration;
    tabController.dispose();
    foodTabController.dispose();
    super.onClose();
  }
}
