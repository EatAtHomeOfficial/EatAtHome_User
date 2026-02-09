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
  final int initialTab;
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
  final LocationService _locationService = Get.find<LocationService>();
  final ApiService _apiService = Get.find<ApiService>();
  final RxInt vegPreference = 0.obs;
  final RxInt userId = 0.obs; // Replace with dynamic user ID
  RxString? userName = "".obs;
  Worker? _locationWorker;
  bool _hasShownBannerInSession =
      false; // Flag to track if banner shown in current session

  // Cache for distance calculations to avoid unnecessary recalculations
  final Map<String, String> _distanceCache = {};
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
      // final homeCtrl = Get.find<HomeController>();
      final api = Get.find<ApiService>();
      if (!api.storageService.isLoggedIn()) {
        setCurrentLocationAsDefault();
        fetchKitchens();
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
        final defaultAddress =
            savedAddresses.firstWhereOrNull((addr) => addr['isDefault'] == 1);
        if (defaultAddress != null) {
          selectAddress(defaultAddress);
          selectedAddressId.value = defaultAddress['id'];
        } else if (savedAddresses.isNotEmpty) {
          selectAddress(savedAddresses.first);
          // FIXED: Add null check for id
          selectedAddressId.value = savedAddresses.first['id'] != null
              ? savedAddresses.first['id'] as int
              : null;
        } else {
          setCurrentLocationAsDefault();
          // selectedAddress.value = {
          //   'type': 'Current',
          //   'fullAddress': _locationService.currentAddress.value,
          //   'phone': 'N/A',
          //   'latitude': _locationService.currentPosition.value?.latitude,
          //   'longitude': _locationService.currentPosition.value?.longitude,
          // };
          // selectedAddressId!.value = null;
          // selectedLocality.value = _locationService.currentLocality.value;
        }
        logger.i(
            'Fetched ${savedAddresses.length} addresses, selectedAddressId: ${selectedAddressId.value}');
      } else {
        logger.e('Failed to fetch addresses: ${response.message}');
        setCurrentLocationAsDefault();
        fetchKitchens();
        Get.snackbar(
            'Error', "No addresses found" ?? 'Failed to fetch addresses');
      }
    } catch (e) {
      logger.e('Error fetching addresses: $e');
      setCurrentLocationAsDefault();
      Get.snackbar('Error', 'Failed to fetch addresses');
    }
  }

  void selectAddress(Map<String, dynamic> address) {
    selectedAddress.value = address;
    // FIXED: Safely handle null id
    selectedAddressId.value =
        address.containsKey('id') && address['id'] != null
            ? address['id'] as int
            : null;
    _updateLocalityFromAddress(address);
    logger.i(
        'Selected address: ${address['fullAddress']}, ID: ${selectedAddressId.value}, Lat: ${address['latitude']}, Lon: ${address['longitude']}');
    // Clear distance cache when address changes
    _distanceCache.clear();
    _lastUserLocationKey = null;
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

  // Use geolocator's distanceBetween which uses more accurate calculations
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) /
        1000; // Convert meters to kilometers
  }

  String calculateDisplayDistance(String kitchenLat, String kitchenLng) {
    try {
      double restaurantLat = double.parse(kitchenLat);
      double restaurantLng = double.parse(kitchenLng);

      // Use selected address coordinates if available, otherwise use current location
      double userLat;
      double userLng;

      if (selectedAddress.value != null &&
          selectedAddress.value!['latitude'] != null &&
          selectedAddress.value!['longitude'] != null) {
        // Use selected address coordinates
        userLat = selectedAddress.value!['latitude'] is double
            ? selectedAddress.value!['latitude'] as double
            : double.parse(selectedAddress.value!['latitude'].toString());
        userLng = selectedAddress.value!['longitude'] is double
            ? selectedAddress.value!['longitude'] as double
            : double.parse(selectedAddress.value!['longitude'].toString());
      } else {
        // Fall back to current location
        userLat = _locationService.currentPosition.value?.latitude ?? 13.084955;
        userLng =
            _locationService.currentPosition.value?.longitude ?? 80.2101333;
      }

      // Create cache key based on user location and kitchen location
      final userLocationKey =
          '${userLat.toStringAsFixed(4)}_${userLng.toStringAsFixed(4)}';
      final cacheKey = '${userLocationKey}_${kitchenLat}_${kitchenLng}';

      // Check if user location changed - clear cache if it did
      if (_lastUserLocationKey != null &&
          _lastUserLocationKey != userLocationKey) {
        _distanceCache.clear();
        logger.i('User location changed, cleared distance cache');
      }
      _lastUserLocationKey = userLocationKey;

      // Check cache first to avoid unnecessary calculations
      if (_distanceCache.containsKey(cacheKey)) {
        return _distanceCache[cacheKey]!;
      }

      // Calculate distance using geolocator (more accurate than Haversine)
      double actualDistance = calculateDistance(
        userLat,
        userLng,
        restaurantLat,
        restaurantLng,
      );

      // Add 40% to the actual distance
      double displayDistance = actualDistance * 1.4;

      String result;
      // Check delivery range based on actual distance (before adding 40%)
      if (displayDistance <= 8) {
        result = "${displayDistance.toStringAsFixed(1)} km";
      } else {
        result = "Out of delivery range";
      }

      // Cache the result
      _distanceCache[cacheKey] = result;

      // Limit cache size to prevent memory issues (keep last 100 calculations)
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
    final address = _locationService.currentAddress.value ?? 'Current Location';
    final locality = _locationService.currentLocality.value ?? 'Loading...';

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

    // Clear distance cache when location changes
    _distanceCache.clear();
    _lastUserLocationKey = null;

    logger.i('Default location set: $address | $locality');
  }

  // Check and show banner popup if not shown in this session
  void checkAndShowBannerPopup() {
    Future.delayed(const Duration(milliseconds: 500), () {
      showBannerPopup();
    });
    // if (!_hasShownBannerInSession && bannerUrl.value.isNotEmpty) {
    //   // Show popup after a short delay to ensure UI is ready
    //   Future.delayed(const Duration(milliseconds: 500), () {
    //     showBannerPopup();
    //   });
    // }
  }

  // Show banner popup dialog
  void showBannerPopup() {
    // if (bannerUrl.value.isEmpty) return;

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
                  // Close button
                  // Padding(
                  //   padding: const EdgeInsets.all(16.0),
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       // Mark popup as shown
                  //       _apiService.storageService
                  //           .saveHasShownBannerPopup(true);
                  //       Get.back();
                  //     },
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: AppColors.primaryColororange,
                  //       foregroundColor: Colors.white,
                  //       minimumSize: const Size(double.infinity, 50),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(8),
                  //       ),
                  //     ),
                  //     child: Text(
                  //       'Close',
                  //       style: GoogleFonts.poppins(
                  //         fontSize: 16,
                  //         fontWeight: FontWeight.w600,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            // Close icon in top right
            Positioned(
              top: -20,
              right: -20,
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () {
                  // Mark popup as shown for this session
                  _hasShownBannerInSession = false;
                  Get.back();
                },
              ),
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
