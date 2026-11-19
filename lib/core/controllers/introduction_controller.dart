


import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../data/services/api_service.dart';
import '../utils/notification_helper.dart';
class IntroductionController extends GetxController {

  final RxBool isLoadingBanner = true.obs;
  final Logger logger = Logger();
   final ApiService _apiService = Get
   .find<ApiService>();
   final List<String> banners = [];
     final RxInt currentCarouselIndex = 0.obs;

       final RxInt backPressCount = 0.obs; // Track back presses
  DateTime lastPressed = DateTime.now();
   

   
    void onInit() {
    super.onInit();
    // fetchBanners();
  }

    void changeCarouselIndex(int index) {
    currentCarouselIndex.value = index;
  }
    
    Future<void> fetchBanners() async {
    try {
      isLoadingBanner.value = true;
      final response = await _apiService.getOffers();
      for (var res in response!.data) {
        banners.add(res.media.first.url.toString());
      }
    } catch (e) {
      logger.e('Error fetching banners: $e');
      NotificationHelper.show('Error', 'Failed to load banners');
    } finally {
      isLoadingBanner.value = false;
    }
  }
}