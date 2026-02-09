// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_food_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavouiteFood _$FavouiteFoodFromJson(Map<String, dynamic> json) => FavouiteFood(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Datum.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$FavouiteFoodToJson(FavouiteFood instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Datum _$DatumFromJson(Map<String, dynamic> json) => Datum(
      id: (json['id'] as num?)?.toInt(),
      restaurantId: (json['restaurant_id'] as num?)?.toInt(),
      kitchenId: (json['kitchen_id'] as num?)?.toInt(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      currency: json['currency'] as String?,
      favoriteId: (json['favorite_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DatumToJson(Datum instance) => <String, dynamic>{
      'id': instance.id,
      'restaurant_id': instance.restaurantId,
      'kitchen_id': instance.kitchenId,
      'name': instance.name,
      'description': instance.description,
      'image': instance.image,
      'currency': instance.currency,
      'favorite_id': instance.favoriteId,
    };
