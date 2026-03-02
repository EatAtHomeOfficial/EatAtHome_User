import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

import '../../features/address/view/address_selection_screen.dart';
import '../../features/auth/views/initial_profileUpdate_screen.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/otp_screen.dart';
import '../../features/auth/views/profile_screen.dart';
import '../../features/auth/views/register_screen.dart';
import '../../features/auth/views/splash_screen.dart';
import '../../features/dashboard/views/dashboard.dart';
import '../../features/dashboard/views/delete_account_screen.dart';
import '../../features/dashboard/views/introduction_screen.dart';
import '../../features/dashboard/views/my_order_details.dart';
import '../../features/dashboard/views/myorders_screen.dart';
import '../../features/dashboard/views/onboarding_screen.dart';
import '../../features/dashboard/views/pricing_policy_screen.dart';
import '../../features/dashboard/views/privacy_policy_screen.dart';
import '../../features/dashboard/views/refund_policy_screen.dart';
import '../../features/favourites/view/favourites_screen.dart';
import '../../features/kitchen/views/kitchenDetailScreen.dart';
import '../../features/kitchen/views/kitchenList_screen.dart';
import '../../features/kitchen/views/search_screen.dart';
import '../../features/kitchen/widget/payment_failure_screen.dart';
import '../../features/kitchen/widget/payment_success_screen.dart';
import '../../features/subscription/subscriptionMeal_screen.dart';
import '../../features/subscription/subscriptionType_screen.dart';
import '../../features/subscription/subscription_cart.dart';
import '../../features/subscription/subscription_myorders.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/myorder_detail_controller.dart';
import '../controllers/myorders_controller.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String dashboard = '/dashboard';
  static const String kitchenList = '/kitchenList';
  static const String kitchenDetail = '/kitchenDetail';
  static const String addAddress = '/add_address';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String register = '/register'; //FavouritesScreen
  static const String initialProfile = '/initialProfile';
  static const String privacyPolicy = '/privacyPolicy';
  static const String pricingPolicy = '/pricingPolicy';
  static const String refundPolicy = '/refundPolicy';
  static const String deleteAccount = '/deleteAccount';
  static const String myProfile = '/myProfile';
  static const String paymentSuccess = '/paymentSuccess';
  static const String paymentFailure = '/paymentFailure';
  static const String favourites = '/favourites';
  static const String search = '/search';
  static const String introduction = '/introduction';
  static const String onboarding = '/onboarding';
  static const String orderDetail = '/orderDetail';
  static const String subscriptionType = '/subscriptionType';
  static const String subscriptionMeal = '/subscriptionMeal';
  static const String subscriptionCart = '/subscriptionCart';
  static const String subscriptionMyOrders = '/subscriptionMyOrders';
  static const String myOrders = '/myOrders';

  static List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => Splash(),
    ),
    GetPage(
      name: dashboard,
      page: () => DashboardScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DashboardController>(() => DashboardController());
      }),
    ),
    GetPage(name: introduction, page: () => const IntroductionScreen()),
    GetPage(name: onboarding, page: () => const OnboardingScreen()),
    GetPage(name: kitchenList, page: () => KitchenListScreen()),
    GetPage(name: kitchenDetail, page: () => KitchenDetailScreen()),
    GetPage(name: addAddress, page: () => const AddAddressScreen()),

    GetPage(
      name: login,
      page: () => LoginScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AuthController>()) {
          Get.put(AuthController());
        }
      }),
    ),
    GetPage(
      name: otp,
      page: () => OtpScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AuthController>()) {
          Get.put(AuthController());
        }
      }),
    ), //RegisterScreen
    GetPage(
      name: register,
      page: () => RegisterScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AuthController>()) {
          Get.put(AuthController());
        }
      }),
    ),
    GetPage(
      name: initialProfile,
      page: () => InitialProfileUpdate(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AuthController>()) {
          Get.put(AuthController());
        }
      }),
    ),
    GetPage(name: privacyPolicy, page: () => PrivacyPolicy()),
    GetPage(name: refundPolicy, page: () => RefundPolicy()),
    GetPage(name: pricingPolicy, page: () => PricingPolicy()),
    GetPage(name: deleteAccount, page: () => DeleteAccount()),
    GetPage(name: myProfile, page: () => MyProfile()),
    GetPage(name: paymentSuccess, page: () => PaymentSuccessScreen()),
    GetPage(name: paymentFailure, page: () => PaymentFailureScreen()),
    GetPage(name: favourites, page: () => FavouritesScreen()),
    GetPage(name: search, page: () => const SearchScreen()),
    GetPage(
      name: orderDetail,
      page: () => const OrderDetailsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OrderDetailsController>(() => OrderDetailsController());
      }),
    ),
    GetPage(
      name: subscriptionType,
      page: () => SubscriptionTypeScreen(),
    ),
    GetPage(
      name: subscriptionMeal,
      page: () => SubscriptionMealScreen(),
    ),
    GetPage(
      name: subscriptionCart,
      page: () => SubscriptionCart(),
    ),
    GetPage(
      name: subscriptionMyOrders,
      page: () => const SubscriptionMyorders(),
    ),
    GetPage(
      name: myOrders,
      page: () => MyOrderScreen(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<MyOrdersController>(tag: 'my_order')) {
          Get.put(MyOrdersController(), tag: 'my_order');
        }
      }),
    ),
    // GetPage(name: signup, page: () => SignupScreen(), binding: AuthBinding()),
    // GetPage(name: home, page: () => HomeScreen(), binding: HomeBinding()),
    // GetPage(name: restaurantDetail, page: () => RestaurantDetailScreen(), binding: HomeBinding()),
    // GetPage(name: cart, page: () => CartScreen(), binding: CartBinding()),
  ];
}
