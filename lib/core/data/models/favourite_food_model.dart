import 'package:json_annotation/json_annotation.dart';

part 'favourite_food_model.g.dart';

@JsonSerializable()
class FavouiteFood {
  FavouiteFood({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final List<Datum>? data;
  final String? message;

  factory FavouiteFood.fromJson(Map<String, dynamic> json) =>
      _$FavouiteFoodFromJson(json);

  Map<String, dynamic> toJson() => _$FavouiteFoodToJson(this);
}

@JsonSerializable()
class Datum {
  Datum({
    required this.id,
    required this.restaurantId,
    required this.kitchenId,
    required this.name,
    required this.description,
    required this.image,
    required this.currency,
    required this.favoriteId,
  });

  final int? id;
  @JsonKey(name: 'restaurant_id')
  final int? restaurantId;
  @JsonKey(name: 'kitchen_id')
  final int? kitchenId;
  final String? name;
  final String? description;
  final String? image;
  final String? currency;

  @JsonKey(name: 'favorite_id')
  final int? favoriteId;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

  Map<String, dynamic> toJson() => _$DatumToJson(this);
}
