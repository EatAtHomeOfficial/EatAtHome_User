import 'package:json_annotation/json_annotation.dart';

part 'favourite_kitchen_model.g.dart';

@JsonSerializable()
class FavouiteKitchen {
    FavouiteKitchen({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final List<Datum>? data;
    final String? message;

    factory FavouiteKitchen.fromJson(Map<String, dynamic> json) => _$FavouiteKitchenFromJson(json);

    Map<String, dynamic> toJson() => _$FavouiteKitchenToJson(this);

}

@JsonSerializable()
class Datum {
    Datum({
        required this.id,
        required this.restaurantId,
        required this.name,
        required this.description,
        required this.image,
        required this.minPrice,
        required this.maxPrice,
        required this.currency,
        required this.favoriteId,
    });

    final int? id;

    @JsonKey(name: 'restaurant_id') 
    final int? restaurantId;
    final String? name;
    final String? description;
    final String? image;

    @JsonKey(name: 'min_price') 
    final String? minPrice;

    @JsonKey(name: 'max_price') 
    final String? maxPrice;
    final String? currency;

    @JsonKey(name: 'favorite_id') 
    final int? favoriteId;

    factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

    Map<String, dynamic> toJson() => _$DatumToJson(this);

}
