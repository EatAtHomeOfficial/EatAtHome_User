import 'package:json_annotation/json_annotation.dart';

part 'search_model.g.dart';

@JsonSerializable()
class Search {
    Search({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final Data? data;
    final String? message;

    factory Search.fromJson(Map<String, dynamic> json) => _$SearchFromJson(json);

    Map<String, dynamic> toJson() => _$SearchToJson(this);

}

@JsonSerializable()
class Data {
    Data({
        required this.kitchens,
        required this.foods,
        required this.enjoy,
    });

    final List<Kitchen>? kitchens;
    final Map<String, List<Food>>? foods;
    final String? enjoy;

    factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

    Map<String, dynamic> toJson() => _$DataToJson(this);

}

@JsonSerializable()
class Food {
    Food({
        required this.id,
        // required this.foodType,
        required this.name,
        required this.standards,
        required this.price,
        // required this.discountPrice,
        required this.description,
        required this.restaurantId,
        // required this.cuisineId,
        required this.categoryId,
        required this.timeSlots,
        required this.foodPreparationTime,
        required this.isSignatureFood,
        required this.isVeg,
        required this.isAvailable,
        required this.createdAt,
        required this.updatedAt,
        required this.restaurant,
        required this.media,
        required this.enjoy,
        required this.dayDuration,
    });

    final int? id;

    // @JsonKey(name: 'food_type') 
    // final List<String>? foodType;
    final String? name;
    final String? standards;
    final dynamic price;

    // @JsonKey(name: 'discount_price') 
    // final String? discountPrice;
    final String? description;

    @JsonKey(name: 'restaurant_id') 
    final int? restaurantId;

    // @JsonKey(name: 'cuisine_id') 
    // final String? cuisineId;

    @JsonKey(name: 'category_id') 
    final String? categoryId;

    @JsonKey(name: 'time_slots') 
    final String? timeSlots;

    @JsonKey(name: 'food_preparation_time') 
    final String? foodPreparationTime;

    @JsonKey(name: 'is_signature_food') 
    final String? isSignatureFood;

    @JsonKey(name: 'is_veg') 
    final String? isVeg;

    @JsonKey(name: 'is_available') 
    final String? isAvailable;

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;

    @JsonKey(name: 'updated_at') 
    final DateTime? updatedAt;
    final Restaurant? restaurant;
    final List<Media>? media;
    final String? enjoy;

    @JsonKey(name: 'day_duration') 
    final String? dayDuration;

    factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);

    Map<String, dynamic> toJson() => _$FoodToJson(this);

}

@JsonSerializable()
class Media {
    Media({
        required this.id,
        required this.url,
    });

    final int? id;
    final String? url;

    factory Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);

    Map<String, dynamic> toJson() => _$MediaToJson(this);

}

@JsonSerializable()
class Restaurant {
    Restaurant({
        required this.id,
        required this.name,
        required this.media,
    });

    final int? id;
    final String? name;
    final List<Media>? media;

    factory Restaurant.fromJson(Map<String, dynamic> json) => _$RestaurantFromJson(json);

    Map<String, dynamic> toJson() => _$RestaurantToJson(this);

}

@JsonSerializable()
class Kitchen {
    Kitchen({
        required this.id,
        required this.name,
        required this.description,
        required this.address,
        required this.latitude,
        required this.longitude,
        required this.city,
        required this.closed,
        required this.active,
        required this.availableForDelivery,
        required this.availableForDinein,
        required this.isOpen,
        required this.isVeg,
        required this.customRate,
        required this.isTestRestaurant,
        required this.weekdayStartTime,
        required this.weekdayEndTime,
        required this.weekendStartTime,
        required this.weekendEndTime,
        required this.preprationTime,
        required this.createdAt,
        required this.updatedAt,
        required this.isUpdatedToday,
        required this.priceRange,
        required this.rate,
        required this.media,
    });

    final int? id;
    final String? name;
    final String? description;
    final String? address;
    final String? latitude;
    final String? longitude;
    final String? city;
    final String? closed;
    final bool? active;

    @JsonKey(name: 'available_for_delivery') 
    final bool? availableForDelivery;

    @JsonKey(name: 'available_for_dinein') 
    final bool? availableForDinein;

    @JsonKey(name: 'is_open') 
    final String? isOpen;

    @JsonKey(name: 'is_veg') 
    final String? isVeg;

    @JsonKey(name: 'custom_rate') 
    final String? customRate;

    @JsonKey(name: 'is_test_restaurant') 
    final String? isTestRestaurant;

    @JsonKey(name: 'weekday_start_time') 
    final String? weekdayStartTime;

    @JsonKey(name: 'weekday_end_time') 
    final String? weekdayEndTime;

    @JsonKey(name: 'weekend_start_time') 
    final String? weekendStartTime;

    @JsonKey(name: 'weekend_end_time') 
    final String? weekendEndTime;

    @JsonKey(name: 'prepration_time') 
    final String? preprationTime;

    @JsonKey(name: 'created_at') 
    final DateTime? createdAt;

    @JsonKey(name: 'updated_at') 
    final DateTime? updatedAt;

    @JsonKey(name: 'is_updated_today') 
    final String? isUpdatedToday;

    @JsonKey(name: 'price_range') 
    final PriceRange? priceRange;
    final String? rate;
    final List<Media>? media;

    factory Kitchen.fromJson(Map<String, dynamic> json) => _$KitchenFromJson(json);

    Map<String, dynamic> toJson() => _$KitchenToJson(this);

}

@JsonSerializable()
class PriceRange {
    PriceRange({
        required this.min,
        required this.max,
    });

    final int? min;
    final int? max;

    factory PriceRange.fromJson(Map<String, dynamic> json) => _$PriceRangeFromJson(json);

    Map<String, dynamic> toJson() => _$PriceRangeToJson(this);

}
