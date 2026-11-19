// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_kitchen_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavouiteKitchen _$FavouiteKitchenFromJson(Map<String, dynamic> json) =>
    FavouiteKitchen(
      success: json['success'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Datum.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$FavouiteKitchenToJson(FavouiteKitchen instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Datum _$DatumFromJson(Map<String, dynamic> json) => Datum(
      id: (json['id'] as num?)?.toInt(),
      restaurantId: (json['restaurant_id'] as num?)?.toInt(),
      name: json['name'] as String?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      minPrice: json['min_price'] as String?,
      maxPrice: json['max_price'] as String?,
      currency: json['currency'] as String?,
      favoriteId: (json['favorite_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DatumToJson(Datum instance) => <String, dynamic>{
      'id': instance.id,
      'restaurant_id': instance.restaurantId,
      'name': instance.name,
      'description': instance.description,
      'image': instance.image,
      'min_price': instance.minPrice,
      'max_price': instance.maxPrice,
      'currency': instance.currency,
      'favorite_id': instance.favoriteId,
    };
