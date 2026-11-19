import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../data/models/favourite_kitchen_model.dart' as kitchen_model;
import '../data/models/favourite_food_model.dart' as food_model;
import '../data/services/api_service.dart';
import 'kitchenDetail_controller.dart';
import '../utils/notification_helper.dart';

class FavouritesController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ApiService apiService = Get.find<ApiService>();
  var selectedTabIndex = 0.obs; // 0: Kitchens, 1: Foods
  var favoriteKitchens = <kitchen_model.Datum>[].obs;
  var favoriteFoods = <food_model.Datum>[].obs;
  var filteredKitchens = <kitchen_model.Datum>[].obs;
  var filteredFoods = <food_model.Datum>[].obs;
  var searchQuery = ''.obs;
  var isLoading = false.obs;
  final Logger logger = Logger();

  late TabController tabController;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        selectedTabIndex.value = tabController.index;
        updateFilteredItems();
      }
    });
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    isLoading.value = true;
    try {
      // Fetch favorite kitchens
      final kitchenResponse = await apiService.getFavoriteKitchens();
      if (kitchenResponse != null && kitchenResponse.success == true) {
        favoriteKitchens.value = kitchenResponse.data ?? [];
        filteredKitchens.value = favoriteKitchens;
        logger.i('Fetched ${favoriteKitchens.length} favorite kitchens');
      } else {
        favoriteKitchens.clear();
        filteredKitchens.clear();
        logger.e('Failed to fetch favorite kitchens');
      }

      // Fetch favorite foods
      final foodResponse = await apiService.getFavoriteFoods();
      if (foodResponse != null && foodResponse.success == true) {
        favoriteFoods.value = foodResponse.data ?? [];
        filteredFoods.value = favoriteFoods;
        logger.i('Fetched ${favoriteFoods.length} favorite foods');
      } else {
        favoriteFoods.clear();
        filteredFoods.clear();
        logger.e('Failed to fetch favorite foods');
      }
    } catch (e) {
      NotificationHelper.show('Error', ApiService.getErrorMessage(e));
      logger.e('Error fetching favorites: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearch(String query) {
    searchQuery.value = query;
    updateFilteredItems();
  }

  void updateFilteredItems() {
    final query = searchQuery.value.toLowerCase();
    if (selectedTabIndex.value == 0) {
      // Filter kitchens
      if (query.isEmpty) {
        filteredKitchens.value = favoriteKitchens;
      } else {
        filteredKitchens.value = favoriteKitchens
            .where((kitchen) =>
                kitchen.name?.toLowerCase().contains(query) ?? false)
            .toList();
      }
    } else {
      // Filter foods
      if (query.isEmpty) {
        filteredFoods.value = favoriteFoods;
      } else {
        filteredFoods.value = favoriteFoods
            .where((food) => food.name?.toLowerCase().contains(query) ?? false)
            .toList();
      }
    }
  }

  Future<void> removeFavorite(int favoriteId,
      {bool isKitchen = false, int? itemId}) async {
    try {
      final success = await apiService.removeFavorite(favoriteId);
      if (success) {
        if (isKitchen) {
          favoriteKitchens
              .removeWhere((kitchen) => kitchen.favoriteId == favoriteId);
          filteredKitchens
              .removeWhere((kitchen) => kitchen.favoriteId == favoriteId);
          // Sync with KitchenController if available
          if (itemId != null &&
              Get.isRegistered<KitchenController>(tag: 'kitchen_$itemId')) {
            try {
              final kitchenController =
                  Get.find<KitchenController>(tag: 'kitchen_$itemId');
              if (kitchenController.kitchen.value?.data?.id == itemId) {
                kitchenController.isKitchenFavorite.value = false;
                logger
                    .i('Synced isKitchenFavorite to false for kitchen $itemId');
              }
            } catch (e) {
              logger.w(
                  'KitchenController for kitchen_$itemId not found, skipping sync: $e');
            }
          }
          logger.i('Kitchen favorite $favoriteId removed');
          NotificationHelper.show('Success', 'Kitchen removed from favorites');
        } else {
          favoriteFoods.removeWhere((food) => food.favoriteId == favoriteId);
          filteredFoods.removeWhere((food) => food.favoriteId == favoriteId);
          // Sync with KitchenController if available
          if (itemId != null &&
              Get.isRegistered<KitchenController>(tag: 'kitchen_$itemId')) {
            try {
              final kitchenController =
                  Get.find<KitchenController>(tag: 'kitchen_$itemId');
              kitchenController.favorites[itemId] = false;
              kitchenController.favorites.refresh();
              logger.i('Synced favorites[$itemId] to false for food $itemId');
            } catch (e) {
              logger.w(
                  'KitchenController for kitchen_$itemId not found, skipping sync: $e');
            }
          }
          logger.i('Food favorite $favoriteId removed');
          NotificationHelper.show('Success', 'Food removed from favorites');
        }
      } else {
        NotificationHelper.show('Error', 'Failed to remove favorite');
        logger.e('Failed to remove favorite $favoriteId');
      }
    } catch (e) {
      NotificationHelper.show('Error', ApiService.getErrorMessage(e));
      logger.e('Error removing favorite $favoriteId: $e');
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }
}
