// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Search _$SearchFromJson(Map<String, dynamic> json) => Search(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : Data.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$SearchToJson(Search instance) => <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Data _$DataFromJson(Map<String, dynamic> json) => Data(
      kitchens: (json['kitchens'] as List<dynamic>?)
          ?.map((e) => Kitchen.fromJson(e as Map<String, dynamic>))
          .toList(),
      foods: (json['foods'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
            k,
            (e as List<dynamic>)
                .map((e) => Food.fromJson(e as Map<String, dynamic>))
                .toList()),
      ),
      enjoy: json['enjoy'] as String?,
    );

Map<String, dynamic> _$DataToJson(Data instance) => <String, dynamic>{
      'kitchens': instance.kitchens,
      'foods': instance.foods,
      'enjoy': instance.enjoy,
    };

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      standards: json['standards'] as String?,
      price: json['price'],
      description: json['description'] as String?,
      restaurantId: (json['restaurant_id'] as num?)?.toInt(),
      categoryId: json['category_id'] as String?,
      timeSlots: json['time_slots'] as String?,
      foodPreparationTime: json['food_preparation_time'] as String?,
      isSignatureFood: json['is_signature_food'] as String?,
      isVeg: json['is_veg'] as String?,
      isAvailable: json['is_available'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      restaurant: json['restaurant'] == null
          ? null
          : Restaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
      enjoy: json['enjoy'] as String?,
      dayDuration: json['day_duration'] as String?,
    );

Map<String, dynamic> _$FoodToJson(Food instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'standards': instance.standards,
      'price': instance.price,
      'description': instance.description,
      'restaurant_id': instance.restaurantId,
      'category_id': instance.categoryId,
      'time_slots': instance.timeSlots,
      'food_preparation_time': instance.foodPreparationTime,
      'is_signature_food': instance.isSignatureFood,
      'is_veg': instance.isVeg,
      'is_available': instance.isAvailable,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'restaurant': instance.restaurant,
      'media': instance.media,
      'enjoy': instance.enjoy,
      'day_duration': instance.dayDuration,
    };

Media _$MediaFromJson(Map<String, dynamic> json) => Media(
      id: (json['id'] as num?)?.toInt(),
      url: json['url'] as String?,
    );

Map<String, dynamic> _$MediaToJson(Media instance) => <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
    };

Restaurant _$RestaurantFromJson(Map<String, dynamic> json) => Restaurant(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RestaurantToJson(Restaurant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'media': instance.media,
    };

Kitchen _$KitchenFromJson(Map<String, dynamic> json) => Kitchen(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      address: json['address'] as String?,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      city: json['city'] as String?,
      closed: json['closed'] as String?,
      active: json['active'] as bool?,
      availableForDelivery: json['available_for_delivery'] as bool?,
      availableForDinein: json['available_for_dinein'] as bool?,
      isOpen: json['is_open'] as String?,
      isVeg: json['is_veg'] as String?,
      customRate: json['custom_rate'] as String?,
      isTestRestaurant: json['is_test_restaurant'] as String?,
      weekdayStartTime: json['weekday_start_time'] as String?,
      weekdayEndTime: json['weekday_end_time'] as String?,
      weekendStartTime: json['weekend_start_time'] as String?,
      weekendEndTime: json['weekend_end_time'] as String?,
      preprationTime: json['prepration_time'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      isUpdatedToday: json['is_updated_today'] as String?,
      priceRange: json['price_range'] == null
          ? null
          : PriceRange.fromJson(json['price_range'] as Map<String, dynamic>),
      rate: json['rate'] as String?,
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => Media.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$KitchenToJson(Kitchen instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'city': instance.city,
      'closed': instance.closed,
      'active': instance.active,
      'available_for_delivery': instance.availableForDelivery,
      'available_for_dinein': instance.availableForDinein,
      'is_open': instance.isOpen,
      'is_veg': instance.isVeg,
      'custom_rate': instance.customRate,
      'is_test_restaurant': instance.isTestRestaurant,
      'weekday_start_time': instance.weekdayStartTime,
      'weekday_end_time': instance.weekdayEndTime,
      'weekend_start_time': instance.weekendStartTime,
      'weekend_end_time': instance.weekendEndTime,
      'prepration_time': instance.preprationTime,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'is_updated_today': instance.isUpdatedToday,
      'price_range': instance.priceRange,
      'rate': instance.rate,
      'media': instance.media,
    };

PriceRange _$PriceRangeFromJson(Map<String, dynamic> json) => PriceRange(
      min: (json['min'] as num?)?.toInt(),
      max: (json['max'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PriceRangeToJson(PriceRange instance) =>
    <String, dynamic>{
      'min': instance.min,
      'max': instance.max,
    };
