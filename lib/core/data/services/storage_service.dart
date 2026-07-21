import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  // final _storage = GetStorage();
  final _box = GetStorage();
  bool isLoggedIn() {
    final token = _box.read('user_token');
    return token != null && token.isNotEmpty;
  }

  void saveUserProfile(Map<String, dynamic> profileData) {
    _box.write("user_profile", profileData);
  }

  Map<String, dynamic>? getUserProfile() {
    return _box.read("user_profile");
  }

  Future<void> removeUserProfile() async {
    _box.remove("user_profile");
  }

  void saveUserId(int userId) {
    _box.write('user_id', userId);
  }

  int? getUserId() {
    return _box.read('user_id');
  }

  Future<void> removeUserId() async {
    await _box.remove('user_id');
  }

  // Save user token
  void saveUserToken(String token) {
    _box.write('user_token', token);
  }

  // Get user token
  String? getUserToken() {
    return _box.read('user_token');
  }

  void saveDeviceToken(String token) {
    _box.write('device_token', token);
  }

  String? getDeviceToken() {
    return _box.read<String>('device_token');
  }

  Future<void> removeDeviceToken() async {
    await _box.remove('device_token');
  }

  // Remove user token
  Future<void> removeUserToken() async {
    await _box.remove('user_token');
    await removeUserId();
    await removeUserProfile();
  }

  // Save wishlist
  void saveWishlist(List<String> wishlist) {
    _box.write('wishlist', wishlist);
  }

  // Get wishlist
  List<String> getWishlist() {
    return List<String>.from(_box.read('wishlist') ?? []);
  }

  // Save cart
  void saveCart(List<Map<String, dynamic>> cart) {
    _box.write('cart', cart);
  }

  // Get cart
  List<Map<String, dynamic>> getCart() {
    return List<Map<String, dynamic>>.from(_box.read('cart') ?? []);
  }

  // Save addresses
  void saveAddresses(List<Map<String, dynamic>> addresses) {
    _box.write('addresses', addresses);
  }

  // Get addresses
  List<Map<String, dynamic>> getAddresses() {
    return List<Map<String, dynamic>>.from(_box.read('addresses') ?? []);
  }

  // Save selected address
  void saveSelectedAddress(Map<String, dynamic>? address) {
    _box.write('selected_address', address);
  }

  // Save has shown banner popup flag
  void saveHasShownBannerPopup(bool value) {
    _box.write('has_shown_banner_popup', value);
  }

  // Get has shown banner popup flag
  bool getHasShownBannerPopup() {
    return _box.read<bool>('has_shown_banner_popup') ?? false;
  }

  // Get selected address
  Map<String, dynamic>? getSelectedAddress() {
    return _box.read('selected_address');
  }

  // New: Store current kitchen ID
  Future<void> setCurrentKitchenId(String kitchenId) async {
    await _box.write('current_kitchen_id', kitchenId);
  }

  String? getCurrentKitchenId() {
    return _box.read('current_kitchen_id');
  }

  Future<void> removeCurrentKitchenId() async {
    await _box.remove('current_kitchen_id');
  }

  bool? getHasSeenOnboarding() {
    return _box.read('hasSeenOnboarding');
  }

  void setHasSeenOnboarding(bool value) {
    _box.write('hasSeenOnboarding', value);
  }

  // Language storage methods
  Future<void> saveLanguageCode(String languageCode) async {
    await _box.write('language_code', languageCode);
  }

  String? getLanguageCode() {
    return _box.read('language_code');
  }

  Future<void> saveCountryCode(String countryCode) async {
    await _box.write('country_code', countryCode);
  }

  String? getCountryCode() {
    return _box.read('country_code');
  }
}
