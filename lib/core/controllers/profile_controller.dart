import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';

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

        logger.i('User profile fetched and stored successfully');
      } else {
        // If API fails, try to load from storage
        _loadProfileFromStorage();
      }
    } catch (e) {
      logger.e('Error fetching user profile: $e');
      // If API fails, try to load from storage
      _loadProfileFromStorage();
      Get.snackbar('Error', 'Failed to load profile. Showing cached data.');
    } finally {
      isLoading.value = false;
    }
  }

  // Load profile from local storage
  void _loadProfileFromStorage() {
    if (storageService.getUserProfile() != null) {
      final profile = storageService.getUserProfile()!;

      final name = profile["name"]?.toString() ?? "";
      userName.value = name;
      nameController.text = name;

      final email = profile["email"]?.toString() ?? "";
      userEmail.value = email;
      emailController.text = email;

      if (profile["custom_fields"] != null) {
        final customFields = profile["custom_fields"] as Map<String, dynamic>;

        if (customFields["phone"] != null) {
          final phoneData = customFields["phone"] as Map<String, dynamic>;
          final phone = phoneData["value"]?.toString() ??
              phoneData["view"]?.toString() ??
              "";
          userMobileNumber.value = phone;
          phoneController.text = phone;
        }

        if (customFields["address"] != null) {
          final addressData = customFields["address"] as Map<String, dynamic>;
          final address = addressData["value"]?.toString() ??
              addressData["view"]?.toString() ??
              "";
          userAddress.value = address;
          addressController.text = address;
        }
      }

      logger.i('Profile loaded from storage');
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
