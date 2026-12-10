import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:logger/web.dart';

import '../../../utils/constants/google_api_constants.dart';
import '../../config/app_config.dart';

import '../../utils/widgets/no_internet_widget.dart';
import '../models/address_model.dart' as address_model;
import '../models/couponList_model.dart' as coupon_model;
import '../models/favourite_food_model.dart';
import '../models/favourite_kitchen_model.dart';
import '../models/home_model.dart';
import '../models/kitchenList_model.dart';
import '../models/kitchen_detailBy_category.dart';
import '../models/kitchen_detail_model.dart';
import '../models/offers_model.dart';
import '../models/order_detail_model.dart';
import '../models/orderlist_model.dart';
import '../models/search_model.dart';
import '../models/settings_model.dart';
import '../models/subscriptionDetail_model.dart';
import '../models/subscriptionCreate_model.dart';
import '../models/subscriptionList_model.dart';
import '../models/subscriptionPending_model.dart';
import '../models/subscriptionMyOrders_model.dart';
import '../models/currentOrders_model.dart';
import '../models/ordersStatus_model.dart' as order_status_model;
import '../models/profile_model.dart';
import '../models/wallet_rewards_model.dart';
import 'connectivity_service.dart';
import 'storage_service.dart';
import '../../utils/notification_helper.dart';

class CartItemAddResult {
  const CartItemAddResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class ApiService extends GetxService {
  final Dio _dio = Dio();
  final StorageService storageService =
      Get.put(StorageService(), permanent: true);
  final ConnectivityService connectivityService =
      Get.put(ConnectivityService(), permanent: true);
  var settings = Rxn<SettingsModel>(null);
  Logger _logger = Logger();
  ApiService() {
    _dio.options.baseUrl = APIConfig.urlsConfig();
    _dio.options.connectTimeout =
        const Duration(seconds: 45); // Increased from 30s
    _dio.options.receiveTimeout =
        const Duration(seconds: 35); // Increased from 25s

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = storageService.getUserToken();
        if (token != null && !options.path.contains('cashfree.com')) {
          options.headers['Authorization'] = 'Bearer $token';
          options.headers['Content-Type'] = 'application/json';
        }
        // Check connectivity before request
        if (!await connectivityService.checkConnection()) {
          if (options.extra['handlePaymentErrors'] != true)
            Get.dialog(
              const NoInternetWidget(),
              barrierDismissible: false,
            );
          return handler.reject(
            DioException(
              requestOptions: options,
              error: 'No internet connection',
            ),
          );
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        // Coupon results are presented by the kitchen's centered dialog.
        final suppressErrorToast =
            e.requestOptions.extra['suppressErrorToast'] == true;
        final isUnauthorized = e.response?.statusCode == 401 &&
            !e.requestOptions.path.contains('cashfree.com');
        final isAuthenticationRequest = RegExp(
          r'login|register|otp|verify',
          caseSensitive: false,
        ).hasMatch(e.requestOptions.path);
        // Show message from response if available
        if (!suppressErrorToast &&
            (!isUnauthorized || isAuthenticationRequest) &&
            e.response?.data != null) {
          final message = ApiService.getErrorMessage(e);
          if (message.isNotEmpty) {
            NotificationHelper.show('Error', message);
          }
        }
        if (isUnauthorized && !isAuthenticationRequest) {
          if (!suppressErrorToast) {
            NotificationHelper.showLoginRequired();
          }
          storageService.removeUserToken();
          storageService.removeUserId();
          storageService.removeUserProfile();
          if (Get.currentRoute != '/login') Get.toNamed('/login');
        } else if (e.requestOptions.extra['handlePaymentErrors'] != true &&
            (e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.receiveTimeout)) {
          // Show no internet widget for slow connection
          Get.dialog(
            NoInternetWidget(
              onRetry: () async {
                if (await connectivityService.checkConnection()) {
                  Get.back();
                  // Retry the request
                  try {
                    final response = await _dio.request(
                      e.requestOptions.path,
                      data: e.requestOptions.data,
                      queryParameters: e.requestOptions.queryParameters,
                      options: Options(
                        method: e.requestOptions.method,
                        headers: e.requestOptions.headers,
                      ),
                    );
                    // Resolve the retry response
                    handler.resolve(response);
                  } catch (retryError) {
                    handler.reject(DioException(
                      requestOptions: e.requestOptions,
                      error: retryError,
                    ));
                  }
                }
              },
            ),
            barrierDismissible: false,
          );
        }
        return handler.next(e);
      },
    ));
  }

  static String getErrorMessage(Object? error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        if (data['errors'] != null && data['errors'] is Map) {
          final errMap = data['errors'] as Map;
          final errDetails = errMap.entries
              .map((e) =>
                  '${e.key}: ${(e.value is List) ? (e.value as List).join(", ") : e.value}')
              .join('; ');
          if (data['message'] != null) {
            return '${data['message']} ($errDetails)';
          }
          return errDetails;
        }
        if (data['message'] != null) {
          return data['message'].toString();
        }
        if (data['error'] != null) {
          return data['error'].toString();
        }
      }
      if (data is String && data.isNotEmpty) {
        return data;
      }
      return error.message?.toString() ?? 'Something went wrong';
    }

    if (error is Exception) {
      final message = error.toString();
      return message.replaceFirst('Exception: ', '');
    }

    return error?.toString() ?? 'Something went wrong';
  }

  Future<String> _getDeviceToken() async {
    try {
      final token = storageService.getDeviceToken();
      return token ?? '';
    } catch (e) {
      Logger().w('Unable to resolve device token: $e');
      return '';
    }
  }

  // NEW: Distance Matrix API helper
  Future<double> getDistanceFromMatrix(double originLat, double originLng,
      double destLat, double destLng) async {
    try {
      // construct request to Google Distance Matrix
      final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/distancematrix/json?origins=$originLat,$originLng&destinations=$destLat,$destLng&key=$kGoogleApiKey&units=metric');
      _logger.d('Distance matrix request: $url');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['rows'] != null && data['rows'].isNotEmpty) {
          final row = data['rows'][0];
          if (row['elements'] != null && row['elements'].isNotEmpty) {
            final element = row['elements'][0];
            if (element['status'] == 'OK' && element['distance'] != null) {
              final meters = element['distance']['value'];
              return meters / 1000.0; // convert to km
            }
          }
        }
      }
    } catch (e) {
      _logger.e('Error fetching distance from matrix: $e');
    }
    // fallback: return -1 to indicate failure
    return -1;
  }

  // GET delivery addresses
  Future<address_model.Addressmodel> getDeliveryAddresses(int userId) async {
    try {
      final response = await _dio.get(
        '/delivery_addresses',
        queryParameters: {'user_id': userId},
      );
      Logger().i(
          'Fetched delivery addresses api : ${response.requestOptions.headers}');
      _logger.d("response realuri : ${response.realUri}");
      Logger().i('Fetched delivery addresses: ${response.data}');
      return address_model.Addressmodel.fromJson(response.data);
    } catch (e) {
      Logger().e('Error fetching delivery addresses: $e');
      throw Exception('Failed to fetch delivery addresses: $e');
    }
  }

  // POST add delivery address
  Future<address_model.Datum> addDeliveryAddress(
      Map<String, dynamic> addressData) async {
    Logger().i('Adding delivery address with data: $addressData');
    try {
      final response = await _dio.post(
        '/delivery_addresses',
        data: addressData,
      );
      Logger()
          .i('Added delivery address request: ${response.requestOptions.path}');
      Logger().i(
          'Added delivery address request data: ${response.requestOptions.data}');
      Logger().i(
          'Added delivery address request headers: ${response.requestOptions.headers}');

      ;
      Logger().i('Added delivery address response: ${response.data}');
      return address_model.Datum.fromJson(response.data['data']);
    } catch (e) {
      Logger().e('Error adding delivery address: $e');
      throw Exception('Failed to add delivery address: $e');
    }
  }

  // PUT update delivery address
  Future<address_model.Datum> updateDeliveryAddress(
      int addressId, Map<String, dynamic> addressData) async {
    try {
      final response = await _dio.put(
        '/delivery_addresses/$addressId',
        data: addressData,
      );
      Logger().i('Updated delivery address: ${response.data}');
      return address_model.Datum.fromJson(response.data['data']);
    } catch (e) {
      Logger().e('Error updating delivery address: $e');
      throw Exception('Failed to update delivery address: $e');
    }
  }

  // ADDED: Fetch version from API
  Future<Map<String, dynamic>?> getVersion() async {
    try {
      final response = await _dio.get('/version');
      Logger().d('Version response: ${response.data}');
      if (response.statusCode == 200) {
        return response.data;
      }
      Logger().e(
          'Failed to fetch version: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching version: $e');
      return null;
    }
  }

  Future<SettingsModel?> getSettings() async {
    try {
      final response = await _dio.get('/settings');
      if (response.statusCode == 200) {
        return SettingsModel.fromJson(response.data);
      } else {
        throw Exception('Failed to load settings: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching settings: ${e.toString()}');
      throw Exception('Failed to load settings: ${e.toString()}');
    }
  }

  //login
  Future<Map<String, dynamic>?> login({required String phone}) async {
    try {
      final deviceToken = await _getDeviceToken();
      Logger().i('Login response: ${deviceToken}');

      final response = await _dio.post(
        '/v2/login',
        data: FormData.fromMap({
          'phone': phone,
          'device_token': deviceToken,
        }),
      );

      Logger().i('Login response status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to send OTP: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Login error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Login error: ${e.toString()}');
      throw Exception('Failed to send OTP: ${e.toString()}');
    }
  }

//login otp
  Future<Map<String, dynamic>?> verifyLoginOtp(
      {required String phone, required String code}) async {
    try {
      final response = await _dio.post(
        '/v2/verify-login',
        data: FormData.fromMap({
          'phone': phone,
          'code': code,
        }),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception(
            'Failed to verify login OTP: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Login OTP verification error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Login OTP verification error: ${e.toString()}');
      throw Exception('Failed to verify login OTP: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>?> resendOtp({required String phone}) async {
    try {
      final response = await _dio.post(
        '/v2/resend-verification-code',
        data: FormData.fromMap({
          'phone': phone,
        }),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to resend OTP: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Resend OTP error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Resend OTP error: ${e.toString()}');
      throw Exception('Failed to resend OTP: ${e.toString()}');
    }
  }

  //register screen
  Future<Map<String, dynamic>?> register(
      {required String phone,
      required String deviceToken,
      String? referralCode}) async {
    try {
      final response = await _dio.post(
        '/v2/register',
        data: FormData.fromMap({
          'phone': phone,
          'device_token': deviceToken,
          if (referralCode?.trim().isNotEmpty == true)
            'referral_code': referralCode!.trim(),
        }),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to register: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Register error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Register error: ${e.toString()}');
      throw Exception('Failed to register: ${e.toString()}');
    }
  }

  //register otp
  Future<Map<String, dynamic>?> verifyRegisterOtp(
      {required String phone, required String code}) async {
    try {
      final response = await _dio.post(
        '/v2/verify-code',
        data: FormData.fromMap({
          'phone': phone,
          'code': code,
          'type': 'Registration',
        }),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception(
            'Failed to verify registration OTP: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Registration OTP verification error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Registration OTP verification error: ${e.toString()}');
      throw Exception('Failed to verify registration OTP: ${e.toString()}');
    }
  }

  // Get user profile
  Future<ProfileData?> getUserProfile() async {
    try {
      final apiToken = storageService.getUserToken();
      if (apiToken == null || apiToken.isEmpty) {
        Logger().e('No API token available for profile fetch');
        throw Exception('User not authenticated');
      }

      final response = await _dio.get(
        '/profile',
        queryParameters: {'api_token': apiToken},
      );

      Logger().d('Profile response URL: ${response.realUri}');
      Logger().d('Profile response: ${response.data}');

      if (response.statusCode == 200) {
        // Handle both Map and String response
        Map<String, dynamic> responseData;
        if (response.data is String) {
          responseData = json.decode(response.data as String);
        } else {
          responseData = response.data as Map<String, dynamic>;
        }

        // Parse response using model
        final profileResponse = ProfileResponse.fromJson(responseData);

        if (profileResponse.success == true && profileResponse.data != null) {
          final profileData = profileResponse.data!;

          // // Store profile in storage (convert to Map for storage)
          // storageService.saveUserProfile(profileData.toJson());
          Logger().i('User profile saved to storage');

          return profileData;
        }

        return null;
      } else {
        throw Exception('Failed to get profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Get profile error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Get profile error: ${e.toString()}');
      throw Exception('Failed to get profile: ${e.toString()}');
    }
  }

//InitialProfileUpdate
  Future<Map<String, dynamic>?> updateProfile({
    required String userId,
    required String apiToken,
    required String name,
    String? phone,
    String? email,
    String? address,
    File? avatar,
    int isProfileComplete = 1,
    String? bio = '',
    double latitude = 0.0,
    double longitude = 0.0,
    String? country = '',
  }) async {
    try {
      final formMap = <String, dynamic>{
        'api_token': apiToken,
        'name': name,
        'is_profile_complete': isProfileComplete,
        'bio': bio ?? '',
        'latitude': latitude,
        'longitude': longitude,
        'country': country ?? '',
      };

      if (phone != null && phone.trim().isNotEmpty) {
        formMap['phone'] = phone.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        formMap['email'] = email.trim();
      }
      if (address != null && address.trim().isNotEmpty) {
        formMap['address'] = address.trim();
      }
      if (avatar != null) {
        formMap['avatar'] = await MultipartFile.fromFile(
          avatar.path,
          filename: avatar.path.split(Platform.pathSeparator).last,
        );
      }

      final response = await _dio.post(
        '/profile/update',
        data: FormData.fromMap(formMap),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is String) {
          return json.decode(response.data as String) as Map<String, dynamic>;
        }
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      Logger().e('Profile update error: ${e.toString()}');
      rethrow;
    } catch (e) {
      Logger().e('Profile update error: ${e.toString()}');
      throw Exception('Failed to update profile: ${e.toString()}');
    }
  }

  //getting home
  Future<GetHome> getKitchens({
    required double myLat,
    required double myLon,
    required double areaLat,
    required double areaLon,
    int enjoy = 1, // Default to Order Now
    int? dayDuration, // Optional for Pre Order
    bool isVegAllRestaurants = false,
    bool isVegRestaurant = false,
  }) async {
    try {
      final queryParameters = {
        'with': 'active,popular',
        'main_content': true,
        'limit': 8,
        'trending': 'week',
        'kitchenType': 2,
        'kitchenList': true,
        'myLat': myLat,
        'myLon': myLon,
        'areaLat': areaLat,
        'areaLon': areaLon,
        'is_veg_all_resturants': isVegAllRestaurants ? 1 : 0,
        'is_veg_resturant': isVegRestaurant ? 1 : 0,
        'popularKitchenType': 2,
        'enjoy': enjoy,
        if (dayDuration != null) 'day_duration': dayDuration,
      };

      final response =
          await _dio.get('/kitchens', queryParameters: queryParameters);

      Logger().d(response.realUri);
      if (response.statusCode == 200) {
        // Logger().d(response.data);
        return GetHome.fromJson(response.data);
      } else {
        throw Exception('Failed to load kitchens: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching kitchens: ${e.toString()}');
      throw Exception('Failed to load kitchens: ${e.toString()}');
    }
  }

  //getting banners
  Future<Offers?> getOffers() async {
    try {
      final response = await _dio.get('/offers');
      if (response.statusCode == 200) {
        return Offers.fromJson(response.data);
      } else {
        throw Exception('Failed to load banners: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching banners: ${e.toString()}');
      throw Exception('Failed to load banners: ${e.toString()}');
    }
  }

  //getting kitchen list
  Future<KitchenList> getKitchenList({
    required double myLat,
    required double myLon,
    required double areaLat,
    required double areaLon,
    int limit = 8,
    int offset = 0,
    int enjoy = 1,
    int? dayDuration, // Optional for Pre Order
    bool isVegRestaurant = false,
    bool isVegAllRestaurants = false,
    String? deliveryDate,
    int numberOfPerson = 0,
  }) async {
    try {
      final queryParameters = {
        'kitchenList': true,
        // 'kitchenType': 2,
        // 'numberOfPerson': numberOfPerson,
        // 'myLat': myLat,
        // 'myLon': myLon,
        // 'areaLat': areaLat,
        // 'areaLon': areaLon,
        // 'limit': limit,
        // 'offset': offset,
        // 'enjoy': enjoy,
        // 'is_veg_resturant': isVegRestaurant ? 1 : 0,
        // 'is_veg_all_resturants': isVegAllRestaurants ? 1 : 0,
        // if (dayDuration != null) 'day_duration': dayDuration,
        // if (deliveryDate != null) 'DeliveryDate': deliveryDate,
      };

      final response =
          await _dio.get('/restaurants', queryParameters: queryParameters);
      Logger().d(response.realUri);
      if (response.statusCode == 200) {
        return KitchenList.fromJson(response.data);
      } else {
        throw Exception(
            'Failed to load kitchen list: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching kitchen list: ${e.toString()}');
      throw Exception('Failed to load kitchen list: ${e.toString()}');
    }
  }

//
  Future<KitchenDetail?> getKitchenDetails(
      {required double myLat,
      required double myLon,
      required double areaLat,
      required double areaLon,
      int enjoy = 1,
      int kitchenId = 0}) async {
    try {
      final response = await _dio.get(
        '/restaurants/$kitchenId',
        queryParameters: {
          'myLat': myLat,
          'myLong': myLon,
          'areaLat': areaLat,
          'areaLong': areaLon,
          'with': 'users',
          'enjoy': enjoy,
        },
      );
      Logger().d(response.realUri);
      if (response.statusCode == 200) {
        return KitchenDetail.fromJson(response.data);
      } else {
        throw Exception(
            'Failed to load kitchen details: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching kitchen details: ${e.toString()}');
      throw Exception('Failed to load kitchen details: ${e.toString()}');
    }
  }

  Future<KitchenDetailfromCategory?> getFoodsByCategory(
      int kitchenId, String categoryId, String isVeg, int enjoy) async {
    try {
      final date = DateTime.now().toIso8601String().split('T')[0];
      final response = await _dio.get(
        '/kitchens/$kitchenId',
        queryParameters: {
          'with': 'foods',
          'date': date,
          'category': categoryId,
          'limit': 100,
          'offset': 0,
          'is_veg': isVeg,
          'enjoy': enjoy,
        },
      );
      Logger().i(response.realUri);
      if (response.statusCode == 200) {
        return KitchenDetailfromCategory.fromJson(response.data, categoryId);
      } else {
        throw Exception(
            'Failed to load foods by category: ${response.statusMessage}');
      }
    } catch (e) {
      Logger().e('Error fetching foods by category: ${e.toString()}');
      throw Exception('Failed to load foods by category: ${e.toString()}');
    }
  }

  Future<bool> favoriteKitchen(int restaurantId) async {
    try {
      final response = await _dio.get(
        '/favorites',
        queryParameters: {
          'restaurant_id': restaurantId,
          'user_id': storageService.getUserId() ?? 0,
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Logger().i('Kitchen $restaurantId favorited successfully');
        return true;
      }
      Logger().e(
          'Failed to favorite kitchen $restaurantId: ${response.statusCode}');
      return false;
    } catch (e) {
      Logger().e('Error favoriting kitchen $restaurantId: $e');
      return false;
    }
  }

  // CHANGE: Added method to favorite a food item
  Future<bool> favoriteFood(int foodId) async {
    try {
      final response = await _dio.post(
        '/favorites/add-food-favorite',
        data: FormData.fromMap({
          'food_id': foodId,
          'user_id': storageService.getUserId() ?? 0,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Logger().i('Food $foodId favorited successfully');
        return true;
      }
      Logger().e('Failed to favorite food $foodId: ${response.statusCode}');
      return false;
    } catch (e) {
      Logger().e('Error favoriting food $foodId: $e');
      return false;
    }
  }

  Future<CartItemAddResult> addCartItem(Map<String, dynamic> cartItem) async {
    try {
      final response = await _dio.post(
        '/carts',
        data: cartItem,
      );
      Logger().d(response.requestOptions.headers);
      Logger().d('Add cart item response: ${response.data}');

      final responseData = response.data;
      if (responseData is Map && responseData['success'] == false) {
        final message = responseData['message'];
        return CartItemAddResult(
          success: false,
          message: message is String ? message : null,
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        Logger().i('Cart item added successfully: ${cartItem['food_id']}');
        return const CartItemAddResult(success: true);
      }
      // CHANGE: Parse error response for detailed message
      Logger().e(
          'Failed to add cart item ${cartItem['food_id']}: ${response.statusCode}, Response: ${response.data}');
      return const CartItemAddResult(success: false);
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final responseMessage =
          responseData is Map ? responseData['message'] : null;
      final message = responseMessage is String ? responseMessage : null;
      Logger().e(
        'Error adding cart item ${cartItem['food_id']}: $e',
      );
      return CartItemAddResult(success: false, message: message);
    } catch (e) {
      Logger().e('Error adding cart item ${cartItem['food_id']}: $e');
      return const CartItemAddResult(success: false);
    }
  }

  Future<Map<String, dynamic>?> getCart(
      Map<String, dynamic> queryParams) async {
    try {
      final response = await _dio.get(
        '/carts',
        queryParameters: queryParams,
      );
      Logger().i(response.realUri);
      Logger().d('Get cart response: ${response.statusMessage}');

      // Check if the response contains a success flag (regardless of status code)
      if (response.data is Map<String, dynamic> &&
          response.data['success'] == false) {
        final message = response.data['message'] ?? 'An error occurred';
        Logger().w('Cart fetch failed: $message');
        NotificationHelper.show('Error', message);
        return null;
      }

      if (response.statusCode == 200) {
        return response.data;
      }
      Logger().e(
          'Failed to fetch cart: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching cart: $e');
      return null;
    }
  }

  /// Remove any coupon applied to the current cart.
  ///
  /// The endpoint doesn't require a body; the authorization token
  /// is handled by the Dio interceptor.
  Future<bool> removeCartCoupon() async {
    try {
      final resp = await _dio.post('/remove-coupon');
      return resp.statusCode == 200 && resp.data['success'] == true;
    } catch (e) {
      Logger().e('Error removing cart coupon: $e');
      NotificationHelper.show('Error', 'Failed to remove coupon');
      return false;
    }
  }

  //update cart
  Future<bool> updateCartItem(int cartId, Map<String, dynamic> payload) async {
    try {
      final response = await _dio.put(
        '/carts/$cartId',
        data: payload,
      );
      Logger().d('Update cart item response: ${response.realUri}');
      Logger().d('Update cart item response: ${payload}');
      if (response.statusCode == 200) {
        Logger().i('Cart item updated successfully: ID $cartId');
        return true;
      }
      Logger().e(
          'Failed to update cart item $cartId: ${response.statusCode}, Response: ${response.data}');
      return false;
    } catch (e) {
      Logger().e('Error updating cart item $cartId: $e');
      return false;
    }
  }

  // New method to remove all cart items
  Future<bool> removeAllCartItems() async {
    try {
      final response = await _dio.get(
        '/carts/remove-all',
        // data: FormData.fromMap({
        //   'user_id': storageService.getUserId()?.toString() ?? '',
        //   'api_token': storageService.getUserToken() ?? '',
        // }),
      );
      Logger().d('Remove all cart items response: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger().i('All cart items removed successfully');
        return true;
      }
      Logger().e(
          'Failed to remove all cart items: ${response.statusCode}, Response: ${response.data}');
      return false;
    } catch (e) {
      Logger().e('Error removing all cart items: $e');
      return false;
    }
  }

//logout
  Future<bool> logout() async {
    try {
      final response = await _dio.get(
        '/logout',
        data: {
          'api_token': storageService.getUserToken() ?? '',
        },
      );

      Logger().d('Logout response: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger().i('Logout successful');
        return true;
      }
      Logger().e(
          'Failed to logout: ${response.statusCode}, Response: ${response.data}');
      return false;
    } catch (e) {
      Logger().e('Error during logout: $e');
      return false;
    }
  }

  //deleteAccount
  Future<Map<String, dynamic>?> deleteAccount({required String email}) async {
    try {
      final response = await _dio.get(
        '/delete-account',
        data: {
          'email': email,
        },
      );

      Logger().d('Logout response: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger().i('Logout successful');
        return response.data;
      } else {
        Logger().e(
            'Failed to logout: ${response.statusCode}, Response: ${response.data}');
        return response.data;
      }
    } catch (e) {
      Logger().e('Error during logout: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload,
      {bool handlePaymentErrors = false}) async {
    try {
      _logger.d('Create order payload: $payload');
      final response = await _dio.post(
        '/orders',
        data: payload,
        options: Options(extra: {
          'suppressErrorToast': handlePaymentErrors,
          'handlePaymentErrors': handlePaymentErrors
        }),
      );
      _logger.d('Create order response: ${response.realUri}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data['success'] == true && response.data['data'] is Map) {
          final orderData = response.data['data'];
          final numId = orderData['id'] ?? orderData['order_id'];
          return {
            'success': true,
            'orderId':
                orderData['custom_payment_id']?.toString() ?? numId?.toString(),
            'numericOrderId': numId,
            'data': orderData,
            'message': response.data['message'] ?? 'Order created successfully',
          };
        } else {
          _logger
              .e('Create order failed: success is false or data is not a map');
          return {
            'success': false,
            'orderId': null,
            'message': response.data['message'] ?? 'Failed to create order',
          };
        }
      } else {
        _logger.e(
            'Create order failed with status: ${response.statusCode}, message: ${response.data['message']}');
        return {
          'success': false,
          'orderId': null,
          'message': response.data['message'] ?? 'Failed to create order',
        };
      }
    } catch (e) {
      _logger.e('Error creating order: $e');
      return {
        'success': false,
        'orderId': null,
        'message': getErrorMessage(e),
      };
    }
  }

  // CHANGED: Log payload and handle 401 errors
  Future<Map<String, dynamic>?> createCashfreeSession(
      Map<String, dynamic> payload,
      {bool handlePaymentErrors = false}) async {
    try {
      Logger().d('Cashfree session payload: $payload'); // ADDED: Log payload
      final response = await _dio.post(
        APIConfig.cashfreeUrl(),
        data: payload,
        options: Options(
          headers: APIConfig.cashfreeHeaders(),
          extra: {
            'suppressErrorToast': handlePaymentErrors,
            'handlePaymentErrors': handlePaymentErrors
          },
          validateStatus: (status) =>
              status != null &&
              status < 500, // ADDED: Allow 4xx for specific handling
        ),
      );
      Logger().d(response.requestOptions.headers);
      Logger().d('Cashfree session response: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else if (response.statusCode == 401) {
        Logger().e('Cashfree authentication failed: ${response.data}');
        if (!handlePaymentErrors)
          NotificationHelper.show('Error',
              'Payment gateway authentication failed. Please try again later.');
        return {
          'message': response.data is Map
              ? response.data['message'] ??
                  'Payment gateway authentication failed.'
              : 'Payment gateway authentication failed.'
        };
      } else if (response.statusCode == 409 &&
          response.data is Map &&
          response.data['code'] == 'order_already_exists') {
        // Surface a structured error so caller can retry with a new order id
        Logger()
            .w('Cashfree order already exists: ${response.data['message']}');
        return {
          'error_code': 'order_already_exists',
          'message': response.data['message'] ??
              'Order already exists. Please retry with a new order.',
        };
      }
      Logger().e(
          'Failed to create Cashfree session: ${response.statusCode}, Response: ${response.data}');
      if (response.data is Map) {
        final error = Map<String, dynamic>.from(response.data as Map);
        return {
          if (error['code'] != null) 'code': error['code'],
          if (error['type'] != null) 'type': error['type'],
          'message': error['message'] ?? 'Failed to create payment session',
        };
      }
      return {'message': 'Failed to create payment session'};
    } catch (e) {
      Logger().e('Error creating Cashfree session: $e');
      return {'message': getErrorMessage(e)};
    }
  }

  // ADDED: Update order payment status
  Future<bool> updateOrderPayment(Map<String, dynamic> data,
      {bool handlePaymentErrors = false}) async {
    try {
      final response = await _dio.post(
        '/orders-update-payment',
        data: FormData.fromMap(data),
        options: Options(
          extra: {
            'suppressErrorToast': handlePaymentErrors,
            'handlePaymentErrors': handlePaymentErrors
          },
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      Logger().d('Order payment update response: ${response.data}');
      if (handlePaymentErrors &&
          response.data is Map &&
          response.data['success'] == false) {
        throw Exception(
            response.data['message'] ?? 'Unable to confirm payment status.');
      }
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      Logger().e('Error updating order payment: $e');
      if (handlePaymentErrors) rethrow;
      return false;
    }
  }

  // ADDED: Fetch favorite kitchens
  Future<FavouiteKitchen?> getFavoriteKitchens() async {
    try {
      final response = await _dio.get('/favorites');
      Logger().d('Favorite kitchens token: ${response.realUri}');
      Logger().d(
          'Favorite kitchens token: ${response.requestOptions.headers.toString()}');
      Logger().d('Favorite kitchens response: ${response.data}');
      if (response.statusCode == 200) {
        return FavouiteKitchen.fromJson(response.data);
      }
      Logger().e(
          'Failed to fetch favorite kitchens: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching favorite kitchens: $e');
      return null;
    }
  }

  // ADDED: Fetch favorite foods
  Future<FavouiteFood?> getFavoriteFoods() async {
    try {
      final response = await _dio.get('/favorites/food-favorite');
      Logger().d('Favorite kitchens token: ${response.realUri}');
      Logger().d('Favorite foods response: ${response.data}');
      if (response.statusCode == 200) {
        return FavouiteFood.fromJson(response.data);
      }
      Logger().e(
          'Failed to fetch favorite foods: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching favorite foods: $e');
      return null;
    }
  }

  // ADDED: Remove favorite (kitchen or food)
  Future<bool> removeFavorite(int favoriteId) async {
    try {
      final response = await _dio.delete('/favorites/$favoriteId');
      Logger().d('Remove favorite response: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger().i('Favorite $favoriteId removed successfully');
        return true;
      }
      Logger().e(
          'Failed to remove favorite $favoriteId: ${response.statusCode}, Response: ${response.data}');
      return false;
    } catch (e) {
      Logger().e('Error removing favorite $favoriteId: $e');
      return false;
    }
  }

  // ADDED: Search kitchens and foods
  Future<Search?> searchKitchens(Map<String, dynamic> params) async {
    try {
      final response = await _dio.get(
        '/kitchen-search',
        queryParameters: params,
      );
      Logger().d('Search response url: ${response.realUri}');
      Logger().d('Search response: ${response.data}');
      if (response.statusCode == 200) {
        return Search.fromJson(response.data);
      }
      Logger().e(
          'Failed to fetch search results: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching search results: $e');
      return null;
    }
  }

  // ADDED: Fetch orders
  Future<Orderlist> getOrders({
    required int userId,
    required String apiToken,
    int limit = 6,
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get(
        '/orders',
        queryParameters: {
          'api_token': apiToken,
          'with':
              'user;foodOrders;foodOrders.food;foodOrders.extras;orderStatus;payment',
          'search': 'user.id:$userId',
          'searchFields': 'user.id:=',
          'orderBy': 'id',
          'sortedBy': 'desc',
          'delivery_dinein': 1,
          'limit': limit,
          'offset': offset,
        },
      );
      Logger().i('Fetched orders payload: ${response.realUri}');
      Logger().i('Fetched orders: ${response.data}');
      return Orderlist.fromJson(response.data);
    } catch (e) {
      Logger().e('Error fetching orders: $e');
      throw Exception('Failed to fetch orders: $e');
    }
  }

  // New method for fetching order details
  Future<OrderDetail?> fetchOrderDetails(int orderId) async {
    try {
      final response = await _dio.get(
        '/orders/$orderId',
        queryParameters: {
          'api_token': storageService.getUserToken() ?? '',
          'with':
              'user;foodOrders;foodOrders.food;foodOrders.extras;orderStatus;deliveryAddress;payment',
        },
      );
      Logger()
          .i('Fetched order details for order $orderId: ${response.realUri}');
      if (response.statusCode == 200) {
        return OrderDetail.fromJson(response.data);
      }
      Logger().e(
          'Failed to fetch order details: ${response.statusCode}, Response: ${response.data}');
      return null;
    } catch (e) {
      Logger().e('Error fetching order details for order $orderId: $e');
      return null;
    }
  }

  Future<List<coupon_model.Datum>> getCoupons(int kitchenId) async {
    try {
      final resp = await _dio.get(
        '/coupons',
        queryParameters: {'kitchen_id': kitchenId},
      );
      Logger().i('Fetched coupons: ${resp.data}');
      final couponResp = coupon_model.Coupon.fromJson(resp.data);
      return couponResp.data ?? [];
    } on DioException catch (e) {
      NotificationHelper.show('Error', 'Failed to load coupons');
      Logger().e(e);
      return [];
    }
  }

  /// Attempts to apply a coupon and returns a result map
  /// { 'success': bool, 'message': String? }
  Future<Map<String, dynamic>> applyCartRewardPoints({int? points}) async {
    if (points != null && points <= 0) {
      throw ArgumentError.value(points, 'points', 'Must be positive');
    }
    final response = await _dio.post(
      'carts/apply-reward-points',
      data: <String, dynamic>{if (points != null) 'points': points},
      options: Options(extra: {'suppressErrorToast': true}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> removeCartRewardPoints() async {
    final response = await _dio.post(
      'carts/remove-reward-points',
      options: Options(extra: {'suppressErrorToast': true}),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<WalletRewards> getWalletRewards() async {
    final token = storageService.getUserToken();
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in to view your rewards.');
    }
    final response = await _dio.get(
      'user/wallet-rewards',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        extra: {'suppressErrorToast': true},
      ),
    );
    final body = response.data;
    if (body is! Map || body['success'] != true || body['data'] is! Map) {
      throw Exception(body is Map
          ? body['message']?.toString() ?? 'Unable to load rewards.'
          : 'Unable to load rewards.');
    }
    return WalletRewards.fromJson(Map<String, dynamic>.from(body['data']));
  }

  Future<Map<String, dynamic>> applyCoupon({
    required int kitchenId,
    required String couponCode,
  }) async {
    try {
      // final token = Get.find<StorageService>().getUserToken() ?? '';
      final data = FormData.fromMap({
        'kitchen_id': kitchenId.toString(),
        'coupon_code': couponCode,
      });

      final resp = await _dio.post(
        '/apply-coupon',
        data: data,
        options: Options(extra: {'suppressErrorToast': true}),
        // options: Options(headers: {'Authorization': token}),
      );

      // The API returns {"success":true,"message":"..."}
      return {
        'success': resp.data['success'] == true,
        'message': resp.data['message'] as String?
      };
    } on DioException catch (e) {
      Logger().e(e);
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Apply failed'
      };
    }
  }

  Future<SubscriptionList> getSubscriptionPlans() async {
    try {
      final response = await _dio.get('/plan');
      Logger().i("Subscription Plans Response: ${response.realUri}");
      Logger().i("Subscription Plans headers: ${response.headers}");
      Logger().i("Subscription Plans Response: ${response.data}");

      return SubscriptionList.fromJson(response.data);
    } catch (e) {
      Logger().e("Error fetching subscription plans: $e");
      throw Exception("Failed to load subscription plans: $e");
    }
  }

  Future<SubscriptionDetail?> getSubscriptionMeal(int planId) async {
    try {
      final response = await _dio.get("/subscriptionmeal/$planId");
      Logger().d("Subscription detail Response: ${response.realUri}");

      Logger().i("Subscription detail Response: ${response.data}");

      return SubscriptionDetail.fromJson(response.data);
    } catch (e) {
      Logger().e("Error fetching subscription detail: $e");
      return null;
    }
  }

  Future<SubscriptionCreateResponse?> createMealSubscription(
      Map<String, dynamic> payload) async {
    try {
      Logger().i("Create subscription payload: $payload");
      Logger().i("Create subscription baseUrl: ${_dio.options.baseUrl}");

      final response = await _dio.post(
        "/meal-subscriptions",
        data: payload,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      Logger().i("Create subscription response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          return SubscriptionCreateResponse.fromJson(body);
        }

        if (body is Map) {
          return SubscriptionCreateResponse.fromJson(
              Map<String, dynamic>.from(body));
        }

        return SubscriptionCreateResponse(
            success: true, message: 'Subscription saved');
      }
      Logger().e(
          "Failed to create subscription: ${response.statusCode}, ${response.data}");
      return null;
    } on DioException catch (e) {
      Logger().e("Error creating subscription: ${e.message}");
      Logger().e("Error response: ${e.response?.data}");
      Logger().e("Error status code: ${e.response?.statusCode}");
      Logger().e("Error request path: ${e.requestOptions.path}");
      Logger().e("Error request data: ${e.requestOptions.data}");

      // Log the full error for debugging
      if (e.response != null) {
        Logger().e("Server error response: ${e.response?.data}");
        Logger().e("Server error headers: ${e.response?.headers}");
      }
      return null;
    } catch (e) {
      Logger().e("Unexpected error creating subscription: $e");
      return null;
    }
  }

  Future<SubscriptionPendingResponse?> getPendingSubscription(
      int userId) async {
    try {
      Logger().i("Fetching pending subscription for user: $userId");
      final response = await _dio.get("/subscription/pending/$userId");
      Logger().i("Pending subscription response: ${response.realUri}");

      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map) {
          final dataMap = body['data'] is Map
              ? Map<String, dynamic>.from(body['data'])
              : Map<String, dynamic>.from(body);
          return SubscriptionPendingResponse(
            success: body['success'] == true || body['status'] == true || true,
            data: SubscriptionPendingData.fromJson(dataMap),
          );
        }
        return SubscriptionPendingResponse(success: true, data: null);
      }
      Logger().e(
          "Failed to fetch pending subscription: ${response.statusCode}, ${response.data}");
      return null;
    } catch (e) {
      Logger().e("Error fetching pending subscription: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> createSubscriptionOrder(
      Map<String, dynamic> payload) async {
    try {
      Logger().i("Create subscription order payload: $payload");
      final response =
          await _dio.post("/subscriptionorder/create-order", data: payload);
      Logger().i("Create subscription order response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      Logger().e(
          "Failed to create subscription order: ${response.statusCode}, ${response.data}");
      return null;
    } catch (e) {
      Logger().e("Error creating subscription order: $e");
      return null;
    }
  }

  Future<bool> updateSubscriptionPayment(Map<String, dynamic> payload) async {
    try {
      Logger().i("Update subscription payment payload: $payload");
      final response = await _dio.post(
        "/subscriptionorder/update-payment",
        data: payload,
      );
      Logger().i("Update subscription payment response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['success'] == true;
      }
      Logger().e(
          "Failed to update subscription payment: ${response.statusCode}, ${response.data}");
      return false;
    } catch (e) {
      Logger().e("Error updating subscription payment: $e");
      return false;
    }
  }

  Future<SubscriptionMyOrdersResponse?> getSubscriptionMyOrders(
      int userId) async {
    try {
      Logger().i("Fetching subscription my orders for user: $userId");
      final response = await _dio.get("/subscriptionorder/my-orders/$userId");
      Logger().i("Subscription my orders response: ${response.data}");

      if (response.statusCode == 200) {
        return SubscriptionMyOrdersResponse.fromJson(response.data);
      }
      Logger().e(
          "Failed to fetch subscription my orders: ${response.statusCode}, ${response.data}");
      return null;
    } catch (e) {
      Logger().e("Error fetching subscription my orders: $e");
      return null;
    }
  }

  // Fetch current orders
  Future<CurrentOrderStatus?> getCurrentOrders() async {
    try {
      Logger().i("Fetching current orders");
      final response = await _dio.get('/current-orders');
      Logger().i("Current orders response type: ${response.data.runtimeType}");
      Logger().i("Current orders response: ${response.data}");

      if (response.statusCode == 200) {
        // Handle both Map and String responses
        Map<String, dynamic> responseData;
        if (response.data is String) {
          responseData =
              json.decode(response.data as String) as Map<String, dynamic>;
        } else if (response.data is Map) {
          responseData = response.data as Map<String, dynamic>;
        } else {
          Logger()
              .e("Unexpected response data type: ${response.data.runtimeType}");
          return null;
        }
        return CurrentOrderStatus.fromJson(responseData);
      }
      Logger().e(
          "Failed to fetch current orders: ${response.statusCode}, ${response.data}");
      return null;
    } catch (e) {
      Logger().e("Error fetching current orders: $e");
      return null;
    }
  }

  // Fetch order statuses (one-time fetch)
  Future<order_status_model.OrderStatus?> getOrderStatuses() async {
    try {
      Logger().i("Fetching order statuses");
      final token = storageService.getUserToken();
      final response = await _dio.get(
        '/api/order_statuses',
        queryParameters: {
          'api_token': token ?? '',
        },
      );
      Logger().i("Order statuses response: ${response.data}");

      if (response.statusCode == 200) {
        return order_status_model.OrderStatus.fromJson(response.data);
      }
      Logger().e(
          "Failed to fetch order statuses: ${response.statusCode}, ${response.data}");
      return null;
    } catch (e) {
      Logger().e("Error fetching order statuses: $e");
      return null;
    }
  }

  // Get order statuses as a stream
  Future<Stream<order_status_model.Datum>> getOrderStatusStream() async {
    try {
      final token = storageService.getUserToken();
      final baseUrl = APIConfig.urlsConfig();
      final apiToken = token ?? '';
      final url = Uri.parse('$baseUrl${"order_statuses"}?api_token=$apiToken');

      Logger().i("Starting order status stream from: $url");

      final client = http.Client();
      final request = http.Request('GET', url);

      // Add authorization header if token exists
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final streamedResponse = await client.send(request);

      // Check response status
      if (streamedResponse.statusCode != 200) {
        Logger().e(
            "Order status stream failed with status: ${streamedResponse.statusCode}");
        client.close();
        return Stream<order_status_model.Datum>.empty();
      }

      // Collect the entire response body first
      final completer = Completer<String>();
      final buffer = StringBuffer();

      streamedResponse.stream.transform(utf8.decoder).listen(
        (chunk) {
          buffer.write(chunk);
        },
        onDone: () {
          completer.complete(buffer.toString());
          client.close();
        },
        onError: (error) {
          Logger().e("Stream read error: $error");
          completer.completeError(error);
          client.close();
        },
      );

      // Wait for the complete response, then parse and stream
      final responseBody = await completer.future;
      Logger().i(
          "Received complete response body: ${responseBody.substring(0, responseBody.length > 200 ? 200 : responseBody.length)}...");

      // Parse the complete JSON response
      final data = json.decode(responseBody) as dynamic;

      // Extract the data array
      List<dynamic> statusList = [];
      if (data is Map<String, dynamic>) {
        final responseData = data['data'];
        if (responseData is List) {
          statusList = responseData;
        } else if (responseData is Map<String, dynamic>) {
          statusList = [responseData];
        }
      } else if (data is List<dynamic>) {
        statusList = data;
      }

      Logger().i("Parsed ${statusList.length} order statuses from stream");

      // Convert to stream of Datum objects
      return Stream.fromIterable(statusList).map((item) {
        try {
          if (item is Map<String, dynamic>) {
            return order_status_model.Datum.fromJson(item);
          }
          throw Exception(
              'Invalid data format: expected Map<String, dynamic>, got ${item.runtimeType}');
        } catch (e) {
          Logger().e("Error parsing order status datum: $e, Item: $item");
          rethrow;
        }
      }).handleError((error) {
        Logger().e("Stream error: $error");
      }, test: (error) => true);
    } catch (e) {
      Logger().e("Error creating order status stream: $e");
      return Stream<order_status_model.Datum>.empty();
    }
  }
}
