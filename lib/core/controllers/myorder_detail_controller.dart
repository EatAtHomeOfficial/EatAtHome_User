import 'package:get/get.dart';
import '../../../core/data/models/order_detail_model.dart';
import '../data/services/api_service.dart';
import '../utils/notification_helper.dart';

class OrderDetailsController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();
  final RxBool isLoading = true.obs;
  final Rx<OrderDetail?> orderDetail = Rx<OrderDetail?>(null);
  final RxInt selectedTabIndex = 0.obs;

  Future<void> fetchOrderDetails(int orderId) async {
    try {
      isLoading.value = true;
      final result = await apiService.fetchOrderDetails(orderId);
      if (result == null) {
        NotificationHelper.show('Error', 'Failed to fetch order details');
      }
      orderDetail.value = result;
    } finally {
      isLoading.value = false;
    }
  }
}
