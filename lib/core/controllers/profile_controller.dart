import 'dart:io';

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
        userName.value = profileData.name ?? "";

        // Email is directly in data (can be null)
        userEmail.value = profileData.email ?? "";

        // Phone is in custom_fields.phone.value or custom_fields.phone.view
        if (profileData.customFields != null) {
          // Get phone from custom_fields
          final phoneField = profileData.customFields!["phone"];
          if (phoneField != null) {
            userMobileNumber.value =
                phoneField.value?.toString() ?? phoneField.view ?? "";
          }

          // Get address from custom_fields
          final addressField = profileData.customFields!["address"];
          if (addressField != null) {
            userAddress.value =
                addressField.value?.toString() ?? addressField.view ?? "";
          }
        }

        // Profile is already saved to storage by API service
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

      // Name is directly in data
      userName.value = profile["name"]?.toString() ?? "";

      // Email is directly in data
      userEmail.value = profile["email"]?.toString() ?? "";

      // Phone and address are in custom_fields
      if (profile["custom_fields"] != null) {
        final customFields = profile["custom_fields"] as Map<String, dynamic>;

        // Get phone from custom_fields
        if (customFields["phone"] != null) {
          final phoneData = customFields["phone"] as Map<String, dynamic>;
          userMobileNumber.value = phoneData["value"]?.toString() ??
              phoneData["view"]?.toString() ??
              "";
        }

        // Get address from custom_fields
        if (customFields["address"] != null) {
          final addressData = customFields["address"] as Map<String, dynamic>;
          userAddress.value = addressData["value"]?.toString() ??
              addressData["view"]?.toString() ??
              "";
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
}
