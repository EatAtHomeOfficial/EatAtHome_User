import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/core/data/models/home_model.dart';

void main() {
  test('parses decimal JSON numbers into integer kitchen fields', () {
    final home = GetHome.fromJson({
      'trending': {
        'data': [
          {
            'id': 10.0,
            'package_items_count': 2.0,
            'restaurant_id': 20.0,
            'media': [],
          },
        ],
      },
      'popular': {
        'data': [
          {
            'id': 30.0,
            'foods': [
              {
                'id': 40.0,
                'price': 125.5,
                'restaurant_id': 30.0,
                'media': [],
              },
            ],
            'media': [],
          },
        ],
      },
    });

    expect(home.trending!.data.single.id, 10);
    expect(home.trending!.data.single.packageItemsCount, 2);
    expect(home.trending!.data.single.restaurantId, 20);
    expect(home.popular!.data.single.id, 30);
    expect(home.popular!.data.single.foods.single.id, 40);
    expect(home.popular!.data.single.foods.single.price, 125);
    expect(home.popular!.data.single.foods.single.restaurantId, 30);
  });
}
