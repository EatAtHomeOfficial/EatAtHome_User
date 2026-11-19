import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

import '../data/models/profile_model.dart';
import '../data/models/wallet_rewards_model.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';
import '../utils/notification_helper.dart';

class ProfileController extends GetxController {
  final storageService = Get.find<StorageService>();
  final apiService = Get.find<ApiService>();
  final Logger logger = Logger();

  RxString userName = "".obs;
  RxString userEmail = "".obs;
  RxString userMobileNumber = "".obs;
  RxString userAddress = "".obs;
  RxBool isEditable = false.obs;
  RxBool isLoading = false.obs;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  Rx<File?> profileImage = Rx<File?>(null);
  RxString profileImageUrl = ''.obs;

  final walletRewards = Rxn<WalletRewards>();
  final isLoadingRewards = false.obs;
  final rewardsError = ''.obs;

  Future<void> fetchWalletRewards() async {
    if (isLoadingRewards.value) return;
    isLoadingRewards.value = true;
    rewardsError.value = '';
    try {
      walletRewards.value = await apiService.getWalletRewards();
    } catch (_) {
      rewardsError.value = 'Unable to load your rewards. Please try again.';
    } finally {
      isLoadingRewards.value = false;
    }
  }

  final ImagePicker picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  // Fetch user profile from API
  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;

      // First try to get from API
      final profileData = await apiService.getUserProfile();

      if (profileData != null) {
        // Map API response to local variables using model
        // Name is directly in data
        final name = profileData.name ?? "";
        userName.value = name;
        nameController.text = name;

        // Email is directly in data (can be null)
        final email = profileData.email ?? "";
        userEmail.value = email;
        emailController.text = email;

        // Phone is in custom_fields.phone.value or custom_fields.phone.view
        String phone = "";
        String address = "";
        if (profileData.customFields != null) {
          final phoneField = profileData.customFields!["phone"];
          if (phoneField != null) {
            phone = phoneField.value?.toString() ?? phoneField.view ?? "";
            userMobileNumber.value = phone;
            phoneController.text = phone;
          }

          final addressField = profileData.customFields!["address"];
          if (addressField != null) {
            address = addressField.value?.toString() ?? addressField.view ?? "";
            userAddress.value = address;
            addressController.text = address;
          }
        }

        if (phone.isEmpty) {
          userMobileNumber.value = "";
          phoneController.text = "";
        }
        if (address.isEmpty) {
          userAddress.value = "";
          addressController.text = "";
        }

        profileImageUrl.value = _extractMediaUrl(profileData);

        storageService.saveUserProfile({
          ...profileData.toJson(),
          'user_name': name,
          'user_email': email,
          'user_mobile_number': userMobileNumber.value,
          'user_address': userAddress.value,
          'user_avatar_url': profileImageUrl.value,
        });

        logger.i('User profile fetched and stored successfully');
      } else {
        // If API fails, try to load from storage
        _loadProfileFromStorage();
      }
    } catch (e) {
      logger.e('Error fetching user profile: $e');
      // If API fails, try to load from storage
      _loadProfileFromStorage();
      NotificationHelper.show('Error', 'Failed to load profile. Showing cached data.');
    } finally {
      isLoading.value = false;
    }
  }

  // Load profile from local storage
  void _loadProfileFromStorage() {
    final profile = storageService.getUserProfile();
    if (profile == null) {
      return;
    }

    final name =
        profile["name"]?.toString() ?? profile["user_name"]?.toString() ?? "";
    userName.value = name;
    nameController.text = name;

    final email =
        profile["email"]?.toString() ?? profile["user_email"]?.toString() ?? "";
    userEmail.value = email;
    emailController.text = email;

    String phone = profile["user_mobile_number"]?.toString() ?? "";
    String address = profile["user_address"]?.toString() ?? "";

    if (profile["custom_fields"] != null &&
        profile["custom_fields"] is Map<String, dynamic>) {
      final customFields = profile["custom_fields"] as Map<String, dynamic>;

      if (customFields["phone"] != null) {
        final phoneData = customFields["phone"] as Map<String, dynamic>;
        phone = phoneData["value"]?.toString() ??
            phoneData["view"]?.toString() ??
            phone;
      }

      if (customFields["address"] != null) {
        final addressData = customFields["address"] as Map<String, dynamic>;
        address = addressData["value"]?.toString() ??
            addressData["view"]?.toString() ??
            address;
      }
    }

    userMobileNumber.value = phone;
    phoneController.text = phone;
    userAddress.value = address;
    addressController.text = address;
    profileImageUrl.value = _getStoredAvatarUrl(profile);

    logger.i('Profile loaded from storage');
  }

  String _extractMediaUrl(ProfileData profileData) {
    if (profileData.media != null && profileData.media!.isNotEmpty) {
      final firstMedia = profileData.media!.first;
      if (firstMedia is Map<String, dynamic>) {
        return firstMedia['url']?.toString() ??
            firstMedia['thumb']?.toString() ??
            '';
      }
    }
    return '';
  }

  String _getStoredAvatarUrl(Map<String, dynamic> profile) {
    if (profile['user_avatar_url'] != null &&
        profile['user_avatar_url'].toString().isNotEmpty) {
      return profile['user_avatar_url'].toString();
    }

    if (profile['media'] != null && profile['media'] is List) {
      final media = profile['media'] as List;
      if (media.isNotEmpty && media.first is Map<String, dynamic>) {
        return media.first['url']?.toString() ??
            media.first['thumb']?.toString() ??
            '';
      }
    }

    if (profile['has_media'] == true && profile['custom_fields'] == null) {
      return profile['user_avatar_url']?.toString() ?? '';
    }

    return '';
  }

  Future<void> updateProfile() async {
    if (!await apiService.connectivityService.checkConnection()) {
      NotificationHelper.show('Error', 'No internet connection');
      return;
    }

    final userId = storageService.getUserId();
    final apiToken = storageService.getUserToken();
    if (userId == null || apiToken == null) {
      NotificationHelper.show('Error', 'User ID or API token not available');
      return;
    }

    final name = nameController.text.trim();
    if (name.isEmpty) {
      NotificationHelper.show('Error', 'Name is required');
      return;
    }

    try {
      isLoading.value = true;
      final response = await apiService.updateProfile(
        userId: userId.toString(),
        apiToken: apiToken,
        name: name,
        email: emailController.text.trim().isNotEmpty
            ? emailController.text.trim()
            : null,
        phone: phoneController.text.trim().isNotEmpty
            ? phoneController.text.trim()
            : null,
        address: addressController.text.trim().isNotEmpty
            ? addressController.text.trim()
            : null,
        avatar: profileImage.value,
      );

      if (response != null && response['success'] == true) {
        final responseData = response['data'] as Map<String, dynamic>?;
        if (responseData != null) {
          final updatedProfile = {
            ...responseData,
            'user_name': responseData['name'],
            'user_email': responseData['email'],
          };

          if (responseData['custom_fields'] != null &&
              responseData['custom_fields'] is Map<String, dynamic>) {
            final customFields =
                responseData['custom_fields'] as Map<String, dynamic>;
            updatedProfile['user_mobile_number'] =
                customFields['phone']?['value']?.toString() ??
                    customFields['phone']?['view']?.toString() ??
                    phoneController.text.trim();
            updatedProfile['user_address'] =
                customFields['address']?['value']?.toString() ??
                    customFields['address']?['view']?.toString() ??
                    addressController.text.trim();
          } else {
            updatedProfile['user_mobile_number'] = phoneController.text.trim();
            updatedProfile['user_address'] = addressController.text.trim();
          }

          storageService.saveUserProfile(updatedProfile);
          await fetchUserProfile();
          isEditable.value = false;
          NotificationHelper.show('Success', 'Profile updated successfully');
        } else {
          NotificationHelper.show('Error', 'Failed to update profile');
        }
      } else {
        NotificationHelper.show('Error',
            response?['message']?.toString() ?? 'Failed to update profile');
      }
    } catch (e) {
      logger.e('Error updating profile: $e');
      NotificationHelper.show('Error', 'Failed to update profile');
    } finally {
      isLoading.value = false;
    }
  }

  Future pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      profileImage.value = File(pickedFile.path);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
