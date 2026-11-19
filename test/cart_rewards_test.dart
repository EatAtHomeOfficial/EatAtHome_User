import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:food_delivery_app/core/controllers/cart_controller.dart';
import 'package:food_delivery_app/core/controllers/home_controller.dart';
import 'package:food_delivery_app/core/data/models/cart_model.dart';
import 'package:food_delivery_app/core/data/services/api_service.dart';
import 'package:food_delivery_app/core/data/services/storage_service.dart';

class FakeStorage extends GetxService implements StorageService {
  @override
  int? getUserId() => 1;
  @override
  String? getUserToken() => 'test-token';
  @override
  bool isLoggedIn() => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeHome extends GetxController implements HomeController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeApi extends GetxService implements ApiService {
  @override
  final StorageService storageService = FakeStorage();
  final calls = <String>[];
  bool applied = false;
  bool fail = false;
  @override
  Future<Map<String, dynamic>> applyCartRewardPoints({int? points}) async {
    expect(points, isNull); // The server selects the maximum eligible points.
    calls.add('apply');
    if (fail) return {'success': false, 'message': 'Minimum order not met'};
    applied = true;
    return {'success': true};
  }

  @override
  Future<Map<String, dynamic>> removeCartRewardPoints() async {
    calls.add('remove');
    applied = false;
    return {'success': true};
  }

  @override
  Future<Map<String, dynamic>?> getCart(
      Map<String, dynamic> queryParams) async {
    calls.add('get');
    return {
      'success': true,
      'data': {
        'items': [],
        'delivery_address_id': '1',
        'porter_delivery_charge': 100,
        'reward_summary': {
          'is_system_enabled': true,
          'available_points': 50,
          'applied_points': applied ? 20 : 0,
          'reward_discount_amount': applied ? 20.2 : 0,
          'can_redeem': true,
          'min_order_required': 10,
          'point_to_inr_rate': 1.01,
        },
      }
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Get.reset());

  test('cart accepts old responses and decimal reward amounts', () {
    expect(Data.fromJson({'items': []}).rewardSummary, isNull);
    final summary = RewardSummary.fromJson({
      'reward_discount_amount': 20.2,
      'min_order_required': 10,
      'point_to_inr_rate': 1.01
    });
    expect(summary.rewardDiscountAmount, 20.2);
    expect(summary.minOrderRequired, 10.0);
    expect(summary.toJson()['point_to_inr_rate'], 1.01);
  });

  test('apply and remove reload cart and update payable amount', () async {
    final api = Get.put<ApiService>(FakeApi()) as FakeApi;
    Get.put<HomeController>(FakeHome());
    final cart = CartController();
    await cart.fetchCart();
    api.calls.clear();
    await cart.setRewardsApplied(true);
    expect(api.calls, ['apply', 'get']);
    expect(cart.rewardSummary.value?.appliedPoints, 20);
    expect(cart.total.value, closeTo(79.8, 0.001));
    expect(cart.displayTotal, 80);
    api.calls.clear();
    await cart.setRewardsApplied(false);
    expect(api.calls, ['remove', 'get']);
    expect(cart.rewardDiscount, 0);
    expect(cart.total.value, 100);
    expect(cart.isUpdatingRewards.value, isFalse);
    cart.onClose();
  });

  test('rejected apply preserves server state and still refreshes cart',
      () async {
    final api = Get.put<ApiService>(FakeApi()) as FakeApi;
    Get.put<HomeController>(FakeHome());
    final cart = CartController();
    await cart.fetchCart();
    api.calls.clear();
    api.fail = true;
    await cart.setRewardsApplied(true);
    expect(api.calls, ['apply', 'get']);
    expect(cart.rewardSummary.value?.appliedPoints, 0);
    expect(cart.rewardError.value, 'Minimum order not met');
    expect(cart.total.value, 100);
    cart.onClose();
  });
}
