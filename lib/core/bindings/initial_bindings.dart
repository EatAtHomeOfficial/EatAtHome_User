import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/favouites_controller.dart';
import '../controllers/kitchenDetail_controller.dart';
import '../controllers/kitchenlist_controller.dart';
import '../controllers/language_controller.dart';
import '../controllers/myorder_detail_controller.dart';
import '../controllers/order_status_controller.dart';
import '../controllers/splash_controller.dart';
import '../data/services/api_service.dart';
import '../data/services/location_service.dart';
import '../data/services/settings_service.dart';
import '../utils/constants/app_color_constants.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiService(), permanent: true);
    Get.put<SettingsService>(SettingsService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<LanguageController>(LanguageController(), permanent: true);
    Get.lazyPut(() => AppColors());

    Get.lazyPut<SplashController>(() => SplashController());
    Get.lazyPut<DashboardController>(
        () => DashboardController()); // AuthController
    Get.lazyPut<CartController>(() => CartController(), tag: 'cart');
    Get.lazyPut<KitchenController>(() => KitchenController());
    Get.lazyPut<KitchenListController>(() => KitchenListController());
    // Get.lazyPut<HomeController>(() => HomeController(initialTab: 0));
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.lazyPut(() => FavouritesController());
    Get.lazyPut(() => OrderDetailsController());
    Get.put<OrderStatusController>(OrderStatusController(), permanent: true);
    // Get.put(()=>KitchenController(),permanent: true);
  }
}
