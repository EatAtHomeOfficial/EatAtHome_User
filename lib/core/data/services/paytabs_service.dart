import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/web.dart';
import 'package:flutter_paytabs_bridge/flutter_paytabs_bridge.dart';
import 'package:flutter_paytabs_bridge/BaseBillingShippingInfo.dart';
import 'package:flutter_paytabs_bridge/PaymentSdkApms.dart';
import 'package:flutter_paytabs_bridge/PaymentSdkConfigurationDetails.dart';
import '../../config/app_config.dart';
import '../../routes/app_router.dart';

import 'storage_service.dart';

class PayTabsUtils {
  static final Logger _logger = Logger();
  static final StorageService _storageService = Get.find<StorageService>();

  static Future<void> initiatePayTabsPayment({
    required double amount,
    required String orderId,
    required String description,
    required BuildContext context,
    String currencyCode = 'SAR',
  }) async {
    try {
      // Check if user is logged in
      if (_storageService.getUserToken() == null) {
        _logger.w('User not logged in');
        Get.snackbar('Error', 'Please log in to make a payment');
        Get.toNamed(AppRoutes.login);
        return;
      }

      // Validate PayTabs credentials
      if (APIConfig.paytabsProfileId.isEmpty ||
          APIConfig.paytabsServerKey.isEmpty ||
          APIConfig.paytabsClientKey.isEmpty) {
        _logger.e(
            'Invalid PayTabs credentials: profileId=${APIConfig.paytabsProfileId}, serverKey=${APIConfig.paytabsServerKey}, clientKey=${APIConfig.paytabsClientKey}');
        Get.snackbar('Error', 'Invalid payment configuration');
        return;
      }

      // Get user profile
      final userProfile = _storageService.getUserProfile() ?? {};
      final userName = userProfile['user_name']?.toString().trim() ?? 'Guest';
      // Validate name (non-empty, no special characters)
      if (userName.isEmpty || RegExp(r'[^a-zA-Z\s]').hasMatch(userName)) {
        _logger.w('Invalid name: $userName');
        Get.snackbar('Error', 'Invalid name format');
        return;
      }
      final userEmail =
          userProfile['user_email']?.toString().trim() ?? 'guest@eatathome.com';
      // Validate email
      if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
          .hasMatch(userEmail)) {
        _logger.w('Invalid email format: $userEmail');
        Get.snackbar('Error', 'Invalid email format');
        return;
      }
      // String userPhone = userProfile['user_mobile_number']?.toString().trim() ?? '596711569';
      // // Validate and format phone number
      // userPhone = userPhone.replaceAll(RegExp(r'[^0-9+]'), ''); // Remove non-numeric characters except +
      // if (!userPhone.startsWith('+966')) {
      //   userPhone = '+966${userPhone.replaceAll(RegExp(r'^\+966'), '')}'; // Ensure +966 prefix
      // }
      // if (!RegExp(r'^\+966\d{9}$').hasMatch(userPhone)) {
      //   _logger.w('Invalid phone format: $userPhone');
      //   Get.snackbar('Error', 'Invalid phone number format');
      //   return;
      // }
      final userAddress =
          userProfile['address']?.toString().trim() ?? 'Riyadh, Saudi Arabia';
      // Validate address (non-empty)
      if (userAddress.isEmpty) {
        _logger.w('Invalid address: $userAddress');
        Get.snackbar('Error', 'Address cannot be empty');
        return;
      }
      // Validate zip code
      const zip = '11461';
      if (!RegExp(r'^\d{5}$').hasMatch(zip)) {
        _logger.w('Invalid zip code: $zip');
        Get.snackbar('Error', 'Invalid zip code');
        return;
      }
      // Validate shipping details explicitly
      final shippingName = userName;
      final shippingEmail = userEmail;
      final shippingPhone = '+966596711569';
      final shippingAddress = userAddress;
      const shippingCity = 'Riyadh';
      const shippingState = 'Riyadh';
      const shippingCountry = 'SA'; // CHANGED: Test with SAU
      const shippingZip = zip;
      if (shippingName.isEmpty ||
          shippingEmail.isEmpty ||
          shippingPhone.isEmpty ||
          shippingAddress.isEmpty ||
          shippingCity.isEmpty ||
          shippingState.isEmpty ||
          shippingCountry.isEmpty ||
          shippingZip.isEmpty) {
        _logger.w(
            'Invalid shipping details: name=$shippingName, email=$shippingEmail, phone=$shippingPhone, '
            'address=$shippingAddress, city=$shippingCity, state=$shippingState, country=$shippingCountry, zip=$shippingZip');
        Get.snackbar('Error', 'All shipping details must be provided');
        return;
      }
      // // Validate shipping country explicitly
      // if (!['SA', 'SAU'].contains(shippingCountry)) {
      //   _logger.w('Invalid shipping country code: $shippingCountry');
      //   Get.snackbar('Error', 'Invalid shipping country code');
      //   return;
      // }
      // PayTabs configuration
      final configuration = PaymentSdkConfigurationDetails(
        profileId: APIConfig.paytabsProfileId,
        serverKey: APIConfig.paytabsServerKey,
        clientKey: APIConfig.paytabsClientKey,
        cartId: orderId,
        cartDescription: description,
        merchantName: 'Eat At Home',
        screentTitle: 'Pay with PayTabs',
        amount: amount,
        currencyCode: currencyCode,
        merchantCountryCode: 'SA', // CHANGED: Revert to SA
        billingDetails: BillingDetails(
          userName,
          userEmail,
          '+966596711569',
          userAddress,
          'SA', // CHANGED: Set to SA
          'Riyadh',
          'Riyadh',
          zip,
        ),
        shippingDetails: ShippingDetails(
          shippingName,
          shippingEmail,
          shippingPhone,
          shippingAddress,
          shippingCountry, // CHANGED: Set to SA
          shippingCity,
          shippingState,
          shippingZip,
        ),
        showBillingInfo: true,
        forceShippingInfo: true,
        alternativePaymentMethods: [
          PaymentSdkAPms.STC_PAY,
          PaymentSdkAPms.URPAY,
          PaymentSdkAPms.TABBY,
          PaymentSdkAPms.TAMARA,
          // PaymentSdkAPms.MADFU, // Confirm with PayTabs support
          PaymentSdkAPms.SAMSUNG_PAY, // Confirm with PayTabs support
        ],
        // Apple Pay configuration (iOS only)
        merchantApplePayIndentifier: APIConfig.paytabsApplePayIdentifier,
        simplifyApplePayValidation: true,
      );

      // Log configuration for debugging
      _logger.d('PayTabs configuration: '
          'profileId=${configuration.profileId}, '
          'cartId=${configuration.cartId}, '
          'amount=${configuration.amount}, '
          'currencyCode=${configuration.currencyCode}, '
          'merchantCountryCode=${configuration.merchantCountryCode}, '
          'billingDetails=[name=${configuration.billingDetails?.name}, '
          'email=${configuration.billingDetails?.email}, '
          'phone=${configuration.billingDetails?.phone}, '
          'address=${configuration.billingDetails?.addressLine}, '
          'city=${configuration.billingDetails?.city}, '
          'state=${configuration.billingDetails?.state}, '
          'country=${configuration.billingDetails?.country}, '
          'zip=${configuration.billingDetails?.zipCode}], '
          'shippingDetails=[name=${configuration.shippingDetails?.name}, '
          'email=${configuration.shippingDetails?.email}, '
          'phone=${configuration.shippingDetails?.phone}, '
          'address=${configuration.shippingDetails?.addressLine}, '
          'city=${configuration.shippingDetails?.city}, '
          'state=${configuration.shippingDetails?.state}, '
          'country=${configuration.shippingDetails?.country}, '
          'zip=${configuration.shippingDetails?.zipCode}], '
          'alternativePaymentMethods=${configuration.alternativePaymentMethods}');

      // Callback to process payment events
      void processPaymentEvent(dynamic event) {
        _logger.d('PayTabs result: $event, '
            'status=${event?["status"]}, '
            'message=${event?["message"]}, '
            'code=${event?["code"]}, '
            'trace=${event?["trace"]}, '
            'data=${event?["data"]}');
        if (event != null && event["status"] == "success") {
          final transactionDetails = event["data"];
          if (transactionDetails["isSuccess"]) {
            _logger.i(
                'Payment successful: Transaction ID ${transactionDetails["transactionReference"]}');
            Get.snackbar('Success', 'Payment completed successfully');
            Get.offNamed(AppRoutes.paymentSuccess, arguments: {
              'transactionId': transactionDetails["transactionReference"],
              'orderId': orderId,
              'amount': amount,
            });
          } else {
            _logger.e(
                'Payment failed: ${transactionDetails["payResponseReturn"]}');
            Get.snackbar('Error',
                transactionDetails["payResponseReturn"] ?? 'Payment failed');
            Get.toNamed(AppRoutes.paymentFailure, arguments: {
              'errorMessage':
                  transactionDetails["payResponseReturn"] ?? 'Payment failed',
              'orderId': orderId,
            });
          }
        } else if (event != null && event["status"] == "error") {
          _logger.e(
              'Payment error: ${event["message"]}, code=${event["code"]}, trace=${event["trace"]}');
          Get.snackbar('Error', event["message"] ?? 'Payment failed');
          Get.toNamed(AppRoutes.paymentFailure, arguments: {
            'errorMessage': event["message"] ?? 'Payment failed',
            'orderId': orderId,
          });
        } else if (event != null &&
            event["status"] == "event" &&
            event["message"] == "cancelled") {
          _logger.w('Payment cancelled by user');
          Get.snackbar('Cancelled', 'Payment was cancelled');
        } else {
          _logger.e('Payment event is null or invalid');
          Get.snackbar('Error', 'An error occurred during payment');
        }
      }

      // Test card payment only to isolate issue
      _logger.d('Initiating card payment');
      await FlutterPaytabsBridge.startCardPayment(
          configuration, processPaymentEvent);
    } catch (e) {
      _logger.e('Error initiating PayTabs payment: $e');
      Get.snackbar('Error', 'An error occurred during payment');
    }
  }
}
