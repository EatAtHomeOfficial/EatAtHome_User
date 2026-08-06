import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import '../data/models/home_model.dart';
import '../data/services/api_service.dart';
import '../data/services/location_service.dart';
import '../utils/constants/app_color_constants.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  int initialTab;
  late TabController tabController;
  final RxInt currentTabIndex = 0.obs;
  final RxInt currentCarouselIndex = 0.obs;
  final RxBool toggleValue = false.obs;
  final RxString selectedDay = 'Today'.obs;
  final RxList<Map<String, dynamic>> savedAddresses =
      <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>?> selectedAddress =
      Rx<Map<String, dynamic>?>(null);
  final Rx<int?> selectedAddressId = Rx<int?>(null);
  final RxString selectedLocality = RxString('Unknown');
  final Rx<LatLng?> currentPosition = Rx<LatLng?>(null);
  final RxList<TrendingDatum> trendingKitchens = <TrendingDatum>[].obs;
  final RxList<RestaurantElement> popularKitchens = <RestaurantElement>[].obs;
  final List<String> banners = [];
  final RxString nearbyText = ''.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingBanner = true.obs;
  final RxString bannerUrl = ''.obs; // Banner URL from fetchKitchens response
  final Logger logger = Logger();
  bool _bannerPopupInProgress = false;
  final LocationService _locationService = Get.find<LocationService>();
  final ApiService _apiService = Get.find<ApiService>();
  final RxInt vegPreference = 0.obs;
  final RxInt userId = 0.obs; // Replace with dynamic user ID
  RxString? userName = "".obs;
  Worker? _locationWorker;
  // NEW: Track if user has manually selected an address (to prevent auto-override)
  bool _isUserAddressManuallySelected = false;

  // Cache for distance calculations to avoid unnecessary recalculations
  final Map<String, String> _distanceCache = {};
  // raw numeric cache keyed by user & kitchen coordinates
  final Map<String, double> _distanceValueCache = {};
  // track in-flight distance matrix requests to avoid duplicates
  final Map<String, Future<double>> _inFlightRequests = {};
  String? _lastUserLocationKey;

  HomeController({required this.initialTab});

  void setInitialIndex(int tabIndex) {
    currentTabIndex.value = tabIndex;
    tabController.animateTo(tabIndex);
    logger.i('Initial tab index set to: $tabIndex');
    // fetchKitchens();
  }

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (tabController.index != currentTabIndex.value) {
        currentTabIndex.value = tabController.index;
        fetchKitchens();
      }
    });
    _locationService.initLocation();
    final Map<String, dynamic>? userProfile =
        _apiService.storageService.getUserProfile();

    userName!.value =
        userProfile != null && userProfile.containsKey('user_name')
            ? userProfile['user_name'] as String
            : '';
    userId.value = _apiService.storageService.getUserId() ?? 0;
    if (!_apiService.storageService.isLoggedIn()) {
      setCurrentLocationAsDefault();
    } else {
      fetchAddresses();
    }

    setInitialIndex(initialTab);
    fetchBanners();
    // if (_apiService.storageService.isLoggedIn()) {
    //   fetchAddresses();
    // }

    logger.d("isloggedin: ${_apiService.storageService.isLoggedIn()}");
    _locationWorker = ever(Get.find<LocationService>().currentPosition, (_) {
      final api = Get.find<ApiService>();
      if (!api.storageService.isLoggedIn()) {
        setCurrentLocationAsDefault();
        fetchKitchens();
      } else if (savedAddresses.isNotEmpty) {
        _selectNearestSavedAddress();
      }
    });

    // if (_apiService.storageService.isLoggedIn()) {
    //   fetchAddresses();
    // } else {
    //   _setCurrentLocationAsDefault();
    // }
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
    tabController.animateTo(index);
    fetchKitchens();
  }

  void changeCarouselIndex(int index) {
    currentCarouselIndex.value = index;
  }

  Future<void> fetchBanners() async {
    try {
      isLoadingBanner.value = true;
      banners.clear();
      final response = await _apiService.getOffers();

      if (response != null) {
        for (var res in response.data) {
          if (res.media.isNotEmpty &&
              res.media.first.url != null &&
              res.media.first.url!.isNotEmpty) {
            banners.add(res.media.first.url!);
          }
        }
      }
    } catch (e) {
      logger.e('Error fetching banners: $e');
      Get.snackbar('Error', 'Failed to load banners');
    } finally {
      isLoadingBanner.value = false;
    }
  }

  void changeDay(String day) {
    selectedDay.value = day;
    fetchKitchens();
  }

  void handleVegToggle(BuildContext context, bool value) {
    if (value) {
      _showVegPreferencePopup(context);
    } else {
      _showDisableVegModePopup(context);
    }
  }

  void toggleSwitch(bool value) {
    toggleValue.value = value;
    logger.i('Veg mode toggled: $value');
    fetchKitchens();
  }

  Future<void> fetchKitchens() async {
    try {
      isLoading.value = true;
      final myLat =
          _locationService.currentPosition.value?.latitude ?? 13.084955;
      final myLon =
          _locationService.currentPosition.value?.longitude ?? 80.2101333;

      // Convert selected address coordinates to double if they exist
      double areaLat = myLat;
      double areaLon = myLon;

      if (selectedAddress.value != null &&
          selectedAddress.value!['latitude'] != null &&
          selectedAddress.value!['longitude'] != null) {
        try {
          areaLat = selectedAddress.value!['latitude'] is double
              ? selectedAddress.value!['latitude'] as double
              : double.parse(selectedAddress.value!['latitude'].toString());
          areaLon = selectedAddress.value!['longitude'] is double
              ? selectedAddress.value!['longitude'] as double
              : double.parse(selectedAddress.value!['longitude'].toString());
          logger.i(
              'Using selected address coordinates: Lat=$areaLat, Lon=$areaLon');
        } catch (e) {
          logger.e(
              'Error parsing address coordinates: $e, using current location');
          areaLat = myLat;
          areaLon = myLon;
        }
      }
      final enjoy = currentTabIndex.value == 0 ? 1 : 2;
      final dayDuration = currentTabIndex.value == 1
          ? (selectedDay.value == 'Today' ? 1 : 2)
          : null;
      final isVegAllRestaurants = toggleValue.value && vegPreference.value == 1;
      final isVegRestaurant = toggleValue.value && vegPreference.value == 2;

      final response = await _apiService.getKitchens(
        myLat: areaLat, //myLat,
        myLon: areaLon, //myLon,
        areaLat: areaLat,
        areaLon: areaLon,
        enjoy: enjoy,
        dayDuration: dayDuration,
        isVegAllRestaurants: isVegAllRestaurants,
        isVegRestaurant: isVegRestaurant,
      );

      trendingKitchens.value = response.trending?.data ?? [];
      popularKitchens.value = response.popular?.data ?? [];
      // Replace "Spots" with "Kitchens" in nearbyText
      final rawNearbyText = response.nearbyText ?? 'Nearby Snacks Spots';
      nearbyText.value = rawNearbyText.replaceAll('Spots', 'Kitchens');
      bannerUrl.value = response.banner!;
      Logger().i('Nearby text: ${nearbyText.value}');

      // Store banner URL for popup
      // if (response.banner?.url != null && response.banner!.url!.isNotEmpty) {
      //   bannerUrl.value = response.banner!.url!;
      //   logger.i('Banner URL received: ${bannerUrl.value}');
      //   // Check and show popup if first time
      //   checkAndShowBannerPopup();
      // }
      checkAndShowBannerPopup();

      logger.i(
          'Fetched ${trendingKitchens.length} trending and ${popularKitchens.length} popular kitchens');
    } catch (e) {
      logger.e('Error fetching kitchens: $e');
      Get.snackbar('Error', 'Failed to load kitchens');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAddresses() async {
    try {
      final userId = _apiService.storageService.getUserId();
      if (userId == null) {
        logger.e('No user ID available for fetching addresses');
        setCurrentLocationAsDefault();
        return;
      }

      final response = await _apiService.getDeliveryAddresses(userId);
      if (response.success == true) {
        savedAddresses.value =
            response.data?.map((datum) => datum.toMap()).toList() ?? [];

        // FIXED: Only auto-select if user hasn't manually selected an address yet
        if (!_isUserAddressManuallySelected) {
          final nearestAddress = _getNearestSavedAddress(
            addresses: savedAddresses,
            currentPosition: _toLatLng(_locationService.currentPosition.value),
          );

          if (nearestAddress != null) {
            selectAddress(nearestAddress);
            selectedAddressId.value = nearestAddress['id'] != null
                ? nearestAddress['id'] as int
                : null;
          } else {
            final defaultAddress = savedAddresses.firstWhereOrNull(
              (addr) => addr['isDefault'] == 1,
            );
            if (defaultAddress != null) {
              selectAddress(defaultAddress);
              selectedAddressId.value = defaultAddress['id'] != null
                  ? defaultAddress['id'] as int
                  : null;
            } else if (savedAddresses.isNotEmpty) {
              selectAddress(savedAddresses.first);
              selectedAddressId.value = savedAddresses.first['id'] != null
                  ? savedAddresses.first['id'] as int
                  : null;
            } else {
              setCurrentLocationAsDefault();
            }
          }
        } else {
          // User had manually selected an address - verify it still exists in the list
          // If not found, select the nearest one
          final currentAddressId = selectedAddressId.value;
          final addressStillExists =
              savedAddresses.any((addr) => addr['id'] == currentAddressId);

          if (!addressStillExists) {
            logger.i(
                'Previously selected address no longer exists, selecting nearest');
            _isUserAddressManuallySelected = false; // Reset flag
            final nearestAddress = _getNearestSavedAddress(
              addresses: savedAddresses,
              currentPosition:
                  _toLatLng(_locationService.currentPosition.value),
            );
            if (nearestAddress != null) {
              selectAddress(nearestAddress);
              selectedAddressId.value = nearestAddress['id'] != null
                  ? nearestAddress['id'] as int
                  : null;
            }
          } else {
            logger.i(
                'User-selected address still exists, keeping it: $currentAddressId');
            // Refresh the selected address data in case it was updated
            final updatedAddress = savedAddresses
                .firstWhere((addr) => addr['id'] == currentAddressId);
            selectedAddress.value = updatedAddress;
            _updateLocalityFromAddress(updatedAddress);
          }
        }

        if (selectedAddress.value == null) {
          setCurrentLocationAsDefault();
        }

        logger.i(
            'Fetched ${savedAddresses.length} addresses, selectedAddressId: ${selectedAddressId.value}');
      } else {
        logger.e('Failed to fetch addresses: ${response.message}');
        setCurrentLocationAsDefault();
        fetchKitchens();
        Get.snackbar('Error', 'No addresses found');
      }
    } catch (e) {
      logger.e('Error fetching addresses: $e');
      setCurrentLocationAsDefault();
      Get.snackbar('Error', 'Failed to fetch addresses');
    }
  }

  LatLng? _toLatLng(Position? position) {
    if (position == null) {
      return null;
    }
    return LatLng(position.latitude, position.longitude);
  }

  void _selectNearestSavedAddress() {
    if (savedAddresses.isEmpty) {
      return;
    }

    final nearestAddress = _getNearestSavedAddress(
      addresses: savedAddresses,
      currentPosition: _toLatLng(_locationService.currentPosition.value),
    );

    if (nearestAddress != null) {
      selectAddress(nearestAddress);
      selectedAddressId.value =
          nearestAddress['id'] != null ? nearestAddress['id'] as int : null;
    }
  }

  Map<String, dynamic>? _getNearestSavedAddress({
    required List<Map<String, dynamic>> addresses,
    required LatLng? currentPosition,
  }) {
    if (addresses.isEmpty || currentPosition == null) {
      return null;
    }

    Map<String, dynamic>? nearestAddress;
    double? nearestDistance;

    for (final address in addresses) {
      final addressLat = _parseCoordinate(address['latitude']);
      final addressLng = _parseCoordinate(address['longitude']);
      if (addressLat == null || addressLng == null) {
        continue;
      }

      final distanceMeters = _calculateDistanceMeters(
        currentPosition.latitude,
        currentPosition.longitude,
        addressLat,
        addressLng,
      );

      if (nearestAddress == null || distanceMeters < nearestDistance!) {
        nearestAddress = address;
        nearestDistance = distanceMeters;
      }
    }

    return nearestAddress;
  }

  double _calculateDistanceMeters(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    const earthRadius = 6371000.0;
    final lat1 = startLat * (3.141592653589793 / 180);
    final lat2 = endLat * (3.141592653589793 / 180);
    final deltaLat = (endLat - startLat) * (3.141592653589793 / 180);
    final deltaLng = (endLng - startLng) * (3.141592653589793 / 180);

    final a = (math.sin(deltaLat / 2) * math.sin(deltaLat / 2)) +
        (math.cos(lat1) *
            math.cos(lat2) *
            math.sin(deltaLng / 2) *
            math.sin(deltaLng / 2));
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double? _parseCoordinate(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    return double.tryParse(value.toString());
  }

  void selectAddress(Map<String, dynamic> address) {
    selectedAddress.value = address;
    // FIXED: Safely handle null id
    selectedAddressId.value = address.containsKey('id') && address['id'] != null
        ? address['id'] as int
        : null;
    // FIXED: Mark address as manually selected by user
    _isUserAddressManuallySelected = true;
    _updateLocalityFromAddress(address);
    logger.i(
        'Selected address: ${address['fullAddress']}, ID: ${selectedAddressId.value}, Lat: ${address['latitude']}, Lon: ${address['longitude']}');
    // When address changes, clear cache so new kitchens get their distances computed
    _distanceCache.clear();
    _distanceValueCache.clear();
    _inFlightRequests.clear();
    _lastUserLocationKey = null;
    logger.i('Cleared distance caches due to address change');
    // Reload kitchens with new address coordinates
    fetchKitchens();
  }

  Future<void> addAddress(Map<String, dynamic> address) async {
    final userId = _apiService.storageService.getUserId();
    try {
      final addressData = {
        'description': address['description'] ?? address['type'],
        'name': address['receiverName'],
        'address_conact': address['phone'],
        'address_type': address['type'],
        'flat_number': address['flatHouse'],
        'address': address['fullAddress'],
        'is_default': address['isDefault'] ?? 0,
        'user_id': userId,
        'latitude': address['latitude'].toString(),
        'longitude': address['longitude'].toString(),
      };
      final newAddress = await _apiService.addDeliveryAddress(addressData);
      savedAddresses.add(newAddress.toMap());
      // if (newAddress.isDefault == true) {
      selectAddress(newAddress.toMap());
      // FIXED: Ensure id is not null
      selectedAddressId.value = newAddress.id != null ? newAddress.id! : null;
      // }
      logger.i(
          'Address added: ${newAddress.address}, ID: ${newAddress.id}, Lat: ${newAddress.latitude}, Lon: ${newAddress.longitude}');
      // fetchKitchens() is already called in selectAddress() above
    } catch (e) {
      logger.e('Error adding address: $e');
      Get.snackbar('Error', 'Failed to add address');
    }
  }

  Future<void> updateAddress(
      int addressId, Map<String, dynamic> address) async {
    // FIXED: Add null check for addressId
    if (addressId == 0) {
      logger.e('Invalid address ID for update: $addressId');
      Get.snackbar('Error', 'Cannot update address with invalid ID');
      return;
    }
    try {
      final addressData = {
        'description': address['description'] ?? address['type'],
        'name': address['receiverName'],
        'address_conact': address['phone'],
        'address_type': address['type'],
        'flat_number': address['flatHouse'],
        'address': address['fullAddress'],
        'is_default': address['isDefault'] ?? 0,
        'user_id': userId.value,
        'latitude': address['latitude'].toString(),
        'longitude': address['longitude'].toString(),
      };
      final updatedAddress =
          await _apiService.updateDeliveryAddress(addressId, addressData);
      final index =
          savedAddresses.indexWhere((addr) => addr['id'] == addressId);
      if (index != -1) {
        savedAddresses[index] = updatedAddress.toMap();
        if (selectedAddress.value?['id'] == addressId) {
          selectAddress(updatedAddress.toMap());
          // FIXED: Ensure id is not null
          selectedAddressId.value =
              updatedAddress.id != null ? updatedAddress.id! : null;
          // fetchKitchens() is already called in selectAddress() above
        }
        savedAddresses.refresh();
      }
      logger.i(
          'Address updated: ${updatedAddress.address}, ID: ${updatedAddress.id}, Lat: ${updatedAddress.latitude}, Lon: ${updatedAddress.longitude}');
    } catch (e) {
      logger.e('Error updating address: $e');
      Get.snackbar('Error', 'Failed to update address');
    }
  }

  void removeAddress(int index) {
    final removedAddress = savedAddresses[index];
    // FIXED: Add null check for id
    final addressId =
        removedAddress['id'] != null ? removedAddress['id'] as int : null;
    if (addressId == null) {
      logger.e('Cannot remove address with null ID');
      Get.snackbar('Error', 'Cannot remove address with invalid ID');
      return;
    }
    savedAddresses.removeAt(index);
    logger.i('Address removed at index: $index, ID: $addressId');
    if (selectedAddress.value != null &&
        selectedAddress.value!['id'] == addressId) {
      // FIXED: Reset manual selection flag when the selected address is deleted
      _isUserAddressManuallySelected = false;
      setCurrentLocationAsDefault();
    }
  }

  Future<void> _updateLocalityFromAddress(Map<String, dynamic> address) async {
    try {
      // First, check if locality already exists in the address map
      if (address.containsKey('locality') &&
          address['locality'] != null &&
          address['locality'].toString().isNotEmpty) {
        selectedLocality.value = address['locality'].toString();
        logger.i('Using locality from address map: ${selectedLocality.value}');
      } else if (address.containsKey('latitude') &&
          address.containsKey('longitude')) {
        // Convert latitude/longitude to double if they're strings
        double lat = address['latitude'] is double
            ? address['latitude'] as double
            : double.parse(address['latitude'].toString());
        double lon = address['longitude'] is double
            ? address['longitude'] as double
            : double.parse(address['longitude'].toString());

        List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
        selectedLocality.value = placemarks.first.locality ?? 'Unknown';
        logger
            .i('Updated locality from coordinates: ${selectedLocality.value}');
      } else {
        // Try to extract from fullAddress
        String fullAddress = address['fullAddress'] ?? '';
        List<String> parts = fullAddress.split(', ');
        selectedLocality.value = parts.length > 1 ? parts[1] : 'Unknown';
        logger.i('Extracted locality from address: ${selectedLocality.value}');
      }

      // Update currentPosition for distance calculations
      if (address.containsKey('latitude') && address.containsKey('longitude')) {
        double lat = address['latitude'] is double
            ? address['latitude'] as double
            : double.parse(address['latitude'].toString());
        double lon = address['longitude'] is double
            ? address['longitude'] as double
            : double.parse(address['longitude'].toString());
        currentPosition.value = LatLng(lat, lon);
      }
    } catch (e) {
      logger.e('Error updating locality: $e');
      selectedLocality.value = address['locality']?.toString() ?? 'Unknown';
    }
  }

  void _showVegPreferencePopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Choose your veg options',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() => RadioListTile<int>(
                    activeColor: AppColors.green1,
                    title: Text(
                      'Veg dishes from all kitchens',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w300),
                    ),
                    value: 1,
                    groupValue: vegPreference.value,
                    onChanged: (value) {
                      vegPreference.value = value!;
                    },
                  )),
              Obx(() => RadioListTile<int>(
                    activeColor: AppColors.green1,
                    title: Text(
                      'Veg dishes from pure veg kitchens',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w300),
                    ),
                    value: 2,
                    groupValue: vegPreference.value,
                    onChanged: (value) {
                      vegPreference.value = value!;
                    },
                  )),
            ],
          ),
          actions: [
            InkWell(
              onTap: () {
                toggleSwitch(true);
                Navigator.of(context).pop();
                logger.i('Veg preference selected: ${vegPreference.value}');
              },
              child: Container(
                decoration: BoxDecoration(
                    color: AppColors.green1,
                    borderRadius: BorderRadius.circular(6)),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                width: MediaQuery.of(context).size.width,
                child: Center(
                  child: Text(
                    "Apply",
                    style: GoogleFonts.poppins(
                      color: AppColors.splashBackground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  void _showDisableVegModePopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          title: Center(
            child: Text(
              'Turn off veg mode?',
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(
            "You'll see all kitchens, including those serving non-veg dishes",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          actions: [
            Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Divider(),
                  TextButton(
                    onPressed: () {
                      toggleSwitch(false);
                      Navigator.of(context).pop();
                      logger.i('Veg mode switched off');
                    },
                    child: Text(
                      'Turn off',
                      style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Divider(),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      logger.i('Kept veg mode');
                    },
                    child: Text(
                      'Keep using this mode',
                      style: GoogleFonts.poppins(
                        color: AppColors.textColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Divider(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // synchronous fallback using geolocator's Haversine distance
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) /
        1000; // Convert meters to kilometers
  }

  /// Return numeric distance (km) between two points.  First tries
  /// Google Distance Matrix API via [ApiService], falling back to the
  /// geolocator calculation if the network call fails.  Results are
  /// cached in memory so the matrix is only hit once per unique coordinate pair.
  /// In-flight requests are deduplicated—if multiple callers request the same
  /// origin/destination pair before the first completes, they all share the
  /// same Future to avoid duplicate API calls.
  Future<double> _getDistance(double userLat, double userLng,
      double restaurantLat, double restaurantLng,
      [String? kitchenName]) async {
    // Normalize cache key with consistent precision to avoid floating-point mismatches
    final cacheKey =
        '${userLat.toStringAsFixed(4)},${userLng.toStringAsFixed(4)}:${restaurantLat.toStringAsFixed(4)},${restaurantLng.toStringAsFixed(4)}';

    // Check numeric cache first
    if (_distanceValueCache.containsKey(cacheKey)) {
      return _distanceValueCache[cacheKey]!;
    }

    // Check if request is already in flight for this pair
    if (_inFlightRequests.containsKey(cacheKey)) {
      logger.i('Reusing in-flight request for $cacheKey');
      return _inFlightRequests[cacheKey]!;
    }

    // Create future for this request
    final future = () async {
      double dist = -1;
      try {
        dist = await _apiService.getDistanceFromMatrix(
            userLat, userLng, restaurantLat, restaurantLng);
        logger.i('Distance Matrix API returned: ${dist} km for $kitchenName');
      } catch (e) {
        logger.e('Matrix call failed: $e');
      }
      if (dist < 0) {
        // matrix failed, use geolocator fallback
        dist =
            calculateDistance(userLat, userLng, restaurantLat, restaurantLng);
        logger.i(
            'Using geolocator fallback for $kitchenName: ${dist.toStringAsFixed(2)} km');
      }
      logger.i('Distance for $kitchenName: ${dist.toStringAsFixed(2)} km');
      return dist;
    }();

    // Track this in-flight request
    _inFlightRequests[cacheKey] = future;

    try {
      // Await the result and cache it
      final dist = await future;
      _distanceValueCache[cacheKey] = dist;

      // Limit cache size to prevent memory issues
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
      // Remove from in-flight tracking when complete
      _inFlightRequests.remove(cacheKey);
    }
  }

  /// Asynchronously calculate display string for distance.  Uses a
  /// cached numeric computation to avoid network calls, and when not
  /// already known will try Google's Distance Matrix API via the
  /// [ApiService].  Falls back to the local geolocator calculation on
  /// failure.
  Future<String> calculateDisplayDistance(String kitchenLat, String kitchenLng,
      [String? kitchenName]) async {
    try {
      double restaurantLat = double.parse(kitchenLat);
      double restaurantLng = double.parse(kitchenLng);

      // Use selected address coordinates if available, otherwise use current location
      double userLat;
      double userLng;

      if (selectedAddress.value != null &&
          selectedAddress.value!['latitude'] != null &&
          selectedAddress.value!['longitude'] != null) {
        userLat = selectedAddress.value!['latitude'] is double
            ? selectedAddress.value!['latitude'] as double
            : double.parse(selectedAddress.value!['latitude'].toString());
        userLng = selectedAddress.value!['longitude'] is double
            ? selectedAddress.value!['longitude'] as double
            : double.parse(selectedAddress.value!['longitude'].toString());
      } else {
        userLat = _locationService.currentPosition.value?.latitude ?? 13.084955;
        userLng =
            _locationService.currentPosition.value?.longitude ?? 80.2101333;
      }

      final userLocationKey =
          '${userLat.toStringAsFixed(4)}_${userLng.toStringAsFixed(4)}';
      final cacheKey = '${userLocationKey}_${kitchenLat}_${kitchenLng}';

      // If user location changed (address selection, GPS update, etc.),
      // clear all caches and in-flight requests since kitchen list will be different
      if (_lastUserLocationKey != null &&
          _lastUserLocationKey != userLocationKey) {
        _distanceCache.clear();
        _distanceValueCache.clear();
        _inFlightRequests.clear();
        logger.i(
            'User location changed from $_lastUserLocationKey to $userLocationKey, cleared all distance caches');
      }
      _lastUserLocationKey = userLocationKey;

      if (_distanceCache.containsKey(cacheKey)) {
        return _distanceCache[cacheKey]!;
      }

      double actualDistance = await _getDistance(
          userLat, userLng, restaurantLat, restaurantLng, kitchenName);

      Logger().i(
          'Calculated distance for $kitchenName: ${actualDistance} km (User: $userLat,$userLng, Kitchen: $restaurantLat,$restaurantLng)');
      double displayDistance = actualDistance;

      String result;
      if (displayDistance <= 10) {
        result = "${displayDistance.toStringAsFixed(1)} kms";
      } else {
        result = "Out of delivery range";
      }

      _distanceCache[cacheKey] = result;
      if (_distanceCache.length > 100) {
        final keysToRemove =
            _distanceCache.keys.take(_distanceCache.length - 100).toList();
        for (var key in keysToRemove) {
          _distanceCache.remove(key);
        }
      }

      return result;
    } catch (e) {
      logger.e("Error calculating distance: $e");
      return "Error calculating distance";
    }
  }

  void setCurrentLocationAsDefault() {
    final address = _locationService.currentAddress.value;
    final locality = _locationService.currentLocality.value;

    selectedAddress.value = {
      'type': 'Current',
      'fullAddress': address,
      'phone': 'N/A',
      'latitude': _locationService.currentPosition.value?.latitude ?? 13.084955,
      'longitude':
          _locationService.currentPosition.value?.longitude ?? 80.2101333,
      'locality': locality,
    };
    selectedAddressId.value = null;
    selectedLocality.value = locality;
    // FIXED: Reset manual selection flag when setting current location as default
    _isUserAddressManuallySelected = false;

    // Clear all caches when location changes programmatically
    _distanceCache.clear();
    _distanceValueCache.clear();
    _inFlightRequests.clear();
    _lastUserLocationKey = null;
    logger.i('Default location set: $address | $locality, caches cleared');
  }

  // Check and show banner popup if not shown before (storage-based)
  void checkAndShowBannerPopup() {
    if (_apiService.storageService.getHasShownBannerPopup() ||
        _bannerPopupInProgress) {
      return;
    }

    _bannerPopupInProgress = true;

    Future.delayed(const Duration(milliseconds: 500), () {
      if (_apiService.storageService.getHasShownBannerPopup()) {
        _bannerPopupInProgress = false;
        return;
      }
      showBannerPopup();
    });
  }

  // Show banner popup dialog only for the first time
  void showBannerPopup() {
    if (_apiService.storageService.getHasShownBannerPopup()) {
      _bannerPopupInProgress = false;
      logger.i('Banner popup already shown, skipping');
      return;
    }

    if (Get.isDialogOpen ?? false) {
      logger.i('Banner popup already open, skipping');
      return;
    }

    var hasClosed = false;
    void closeBannerPopup() {
      if (hasClosed) return;
      hasClosed = true;
      _apiService.storageService.saveHasShownBannerPopup(true);
      _bannerPopupInProgress = false;
      logger.i('Banner popup marked as shown in storage');
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }

    Future.delayed(const Duration(seconds: 5), () {
      if (!hasClosed && (Get.isDialogOpen ?? false)) {
        closeBannerPopup();
      }
    });

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        // shape: RoundedRectangleBorder(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 150,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Banner Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                      bottom: Radius.circular(16),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: bannerUrl.value,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 150,
                      placeholder: (context, url) => Container(
                        height: 150,
                        color: AppColors.greyColor.withOpacity(0.2),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 150,
                        color: AppColors.greyColor.withOpacity(0.2),
                        child: Icon(
                          Icons.broken_image,
                          size: 50,
                          color: AppColors.greyColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Close icon in top right
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: GestureDetector(
                  onTap: closeBannerPopup,
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              // child: IconButton(
              //   icon: InkWell(
              //     onTap: () {
              //       _apiService.storageService.saveHasShownBannerPopup(true);
              //       logger.i('Banner popup marked as shown in storage');
              //       Get.back();
              //     },
              //     child: Container(
              //       padding: const EdgeInsets.all(4),
              //       decoration: BoxDecoration(
              //         color: Colors.black.withOpacity(0.5),
              //         shape: BoxShape.circle,
              //       ),
              //       child: GestureDetector(
              //         onTap: () {
              //           _apiService.storageService
              //               .saveHasShownBannerPopup(true);
              //           logger.i('Banner popup marked as shown in storage');
              //           Get.back();
              //         },
              //         child: Container(
              //           color: Colors.yellow,
              //           child: const Icon(
              //             Icons.close,
              //             color: Colors.white,
              //             size: 20,
              //           ),
              //         ),
              //       ),
              //     ),
              //   ),
              //   onPressed: () {
              //     // Mark banner popup as shown in storage (only show once)
              //     _apiService.storageService.saveHasShownBannerPopup(true);
              //     logger.i('Banner popup marked as shown in storage');
              //     Get.back();
              //   },
              // ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  void onClose() {
    _locationWorker?.dispose();
    tabController.dispose();
    // Clear cache on close
    _distanceCache.clear();
    super.onClose();
  }
}
