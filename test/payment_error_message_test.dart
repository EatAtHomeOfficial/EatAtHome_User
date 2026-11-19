import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/core/data/services/api_service.dart';

void main() {
  test('preserves exact payment gateway error text', () {
    const message = 'NOT_AVAILABLE is not a trusted source. App should be installed from play store or another whitelisted app store.';
    final request = RequestOptions(path: '/orders');
    final error = DioException(requestOptions: request,
      response: Response(requestOptions: request, statusCode: 400, data: {'message': message}));
    expect(ApiService.getErrorMessage(error), message);
  });
  test('preserves verification failure without Exception prefix', () {
    expect(ApiService.getErrorMessage(Exception('Payment verification pending')), 'Payment verification pending');
  });
}
