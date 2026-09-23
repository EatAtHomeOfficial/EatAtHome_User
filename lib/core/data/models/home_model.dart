int? _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  return value == null ? null : int.tryParse(value.toString());
}

class GetHome {
  GetHome({
    required this.trending,
    required this.popular,
    required this.nearbyText,
    required this.banner,
    required this.dynamicImage,
    required this.exclusive,
  });

  final Trending? trending;

  final Popular? popular;
  final Exclusive? exclusive;

  final String? nearbyText;
  final String? banner;
  final String? dynamicImage;

  factory GetHome.fromJson(Map<String, dynamic> json) {
    return GetHome(
      trending:
          json["trending"] == null ? null : Trending.fromJson(json["trending"]),
      popular:
          json["popular"] == null ? null : Popular.fromJson(json["popular"]),
      exclusive: json["exclusive"] == null
          ? null
          : Exclusive.fromJson(json["exclusive"]),
      nearbyText: json["nearby_text"],
      banner: json["banner_image_url"] == null
          ? null
          : json["banner_image_url"] as String,
      dynamicImage: json["dynamic_image"] == null
          ? null
          : json["dynamic_image"] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        "trending": trending?.toJson(),
        "popular": popular?.toJson(),
        "nearby_text": nearbyText,
        "banner": banner,
        "dynamic_image": dynamicImage,
        "exclusive": exclusive?.toJson(),
      };
}

class Exclusive {
  Exclusive({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final List<RestaurantElement> data;
  final String? message;

  factory Exclusive.fromJson(Map<String, dynamic> json) {
    return Exclusive(
      success: json["success"],
      data: json["data"] == null
          ? []
          : List<RestaurantElement>.from(
              json["data"]!.map((x) => RestaurantElement.fromJson(x))),
      message: json["message"],
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data.map((x) => x.toJson()).toList(),
        "message": message,
      };
}

class Banner {
  Banner({
    required this.url,
  });

  final String? url;

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      url: json["url"],
    );
  }

  Map<String, dynamic> toJson() => {
        "url": url,
      };
}

class Popular {
  Popular({
    required this.data,
  });

  final List<RestaurantElement> data;

  factory Popular.fromJson(Map<String, dynamic> json) {
    return Popular(
      data: json["data"] == null
          ? []
          : List<RestaurantElement>.from(
              json["data"]!.map((x) => RestaurantElement.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class RestaurantElement {
  RestaurantElement({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.isOpen,
    required this.isVeg,
    required this.customRate,
    required this.rate,
    required this.media,
    required this.foods,
    required this.preprationTime,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? address;
  final String? latitude;
  final String? longitude;
  final String? city;

  final String? isOpen;
  final String? isVeg;
  final String? customRate;
  final String? rate;
  final String? preprationTime;
  final List<Media> media;
  final List<Food> foods;

  factory RestaurantElement.fromJson(Map<String, dynamic> json) {
    return RestaurantElement(
      id: _asInt(json["id"]),
      name: json["name"],
      description: json["description"],
      address: json["address"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      city: json["city"],
      isOpen: json["is_open"],
      isVeg: json["is_veg"],
      customRate: json["custom_rate"],
      preprationTime: json["prepration_time"],
      rate: json["rate"],
      foods: json["foods"] == null
          ? []
          : List<Food>.from(json["foods"]!.map((x) => Food.fromJson(x))),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "city": city,
        "is_open": isOpen,
        "is_veg": isVeg,
        "custom_rate": customRate,
        "rate": rate,
        "media": media.map((x) => x.toJson()).toList(),
        "foods": foods.map((x) => x.toJson()).toList(),
      };
}

class Media {
  Media({
    required this.url,
    required this.thumb,
    required this.icon,
  });

  final String? url;
  final String? thumb;
  final String? icon;

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      url: json["url"],
      thumb: json["thumb"],
      icon: json["icon"],
    );
  }

  Map<String, dynamic> toJson() => {
        "url": url,
        "thumb": thumb,
        "icon": icon,
      };
}

class Trending {
  Trending({
    required this.data,
  });

  final List<TrendingDatum> data;

  factory Trending.fromJson(Map<String, dynamic> json) {
    return Trending(
      data: json["data"] == null
          ? []
          : List<TrendingDatum>.from(
              json["data"]!.map((x) => TrendingDatum.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class TrendingDatum {
  TrendingDatum({
    required this.id,
    required this.type,
    required this.name,
    required this.price,
    required this.discountPrice,
    required this.description,
    required this.packageItemsCount,
    required this.deliverable,
    required this.restaurantId,
    required this.cuisineId,
    required this.categoryId,
    required this.foodPreparationTime,
    required this.preorderPreprationTime,
    required this.isSignatureFood,
    required this.isVeg,
    required this.isAvailable,
    required this.latitude,
    required this.longitude,
    required this.restaurant,
    required this.media,
  });

  // final String? distance;
  // final String? area;
  // final String? foodCount;
  final int? id;
  final String? type;
  // final String? dates;
  // final List<String> foodType;
  final String? name;
  // final String? standards;
  final dynamic price;
  final String? discountPrice;
  final String? description;
  // final String? ingredients;
  final int? packageItemsCount;
  // final int? weight;
  // final String? unit;
  // final bool? featured;
  final bool? deliverable;
  final int? restaurantId;
  final String? cuisineId;
  final String? categoryId;
  // final List<SeparateItem> separateItem;
  // final String? timeSlots;
  final String? foodPreparationTime;
  final String? preorderPreprationTime;
  // final String? everyday;
  // final String? daywise;
  // final String? days;
  final String? isSignatureFood;
  final String? isVeg;
  final String? isAvailable;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final String? latitude;
  final String? longitude;
  // final List<dynamic> customFields;
  // final bool? hasMedia;
  final RestaurantElement? restaurant;
  final List<Media> media;

  factory TrendingDatum.fromJson(Map<String, dynamic> json) {
    return TrendingDatum(
      id: _asInt(json["id"]),
      type: json["type"],
      name: json["name"],
      price: json["price"],
      discountPrice: json["discount_price"],
      description: json["description"],
      packageItemsCount: _asInt(json["package_items_count"]),
      deliverable: json["deliverable"],
      restaurantId: _asInt(json["restaurant_id"]),
      cuisineId: json["cuisine_id"],
      categoryId: json["category_id"],
      foodPreparationTime: json["food_preparation_time"],
      preorderPreprationTime: json["preorder_prepration_time"],
      isSignatureFood: json["is_signature_food"],
      isVeg: json["is_veg"],
      isAvailable: json["is_available"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      restaurant: json["restaurant"] == null
          ? null
          : RestaurantElement.fromJson(json["restaurant"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "name": name,
        "price": price,
        "discount_price": discountPrice,
        "description": description,
        "package_items_count": packageItemsCount,
        "deliverable": deliverable,
        "restaurant_id": restaurantId,
        "cuisine_id": cuisineId,
        "category_id": categoryId,
        "food_preparation_time": foodPreparationTime,
        "preorder_prepration_time": preorderPreprationTime,
        "is_signature_food": isSignatureFood,
        "is_veg": isVeg,
        "is_available": isAvailable,
        "latitude": latitude,
        "longitude": longitude,
        "restaurant": restaurant?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
      };
}

class Food {
  Food({
    required this.id,
    required this.name,
    required this.price,
    required this.discountPrice,
    required this.description,
    required this.restaurantId,
    required this.cuisineId,
    required this.categoryId,
    required this.timeSlots,
    required this.foodPreparationTime,
    required this.preorderPreprationTime,
    required this.isSignatureFood,
    required this.isVeg,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
    required this.media,
  });

  final int? id;

  final String? name;

  final int? price;
  final String? discountPrice;
  final String? description;

  final int? restaurantId;
  final String? cuisineId;
  final String? categoryId;

  final dynamic timeSlots;
  final String? foodPreparationTime;
  final dynamic preorderPreprationTime;

  final String? isSignatureFood;
  final String? isVeg;
  final String? isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final List<Media> media;

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: _asInt(json["id"]),
      name: json["name"],
      price: _asInt(json["price"]),
      discountPrice: json["discount_price"],
      description: json["description"],
      restaurantId: _asInt(json["restaurant_id"]),
      cuisineId: json["cuisine_id"],
      categoryId: json["category_id"],
      timeSlots: json["time_slots"],
      foodPreparationTime: json["food_preparation_time"] ?? "",
      preorderPreprationTime: json["preorder_prepration_time"] ?? "",
      isSignatureFood: json["is_signature_food"],
      isVeg: json["is_veg"],
      isAvailable: json["is_available"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "price": price,
        "discount_price": discountPrice,
        "description": description,
        "restaurant_id": restaurantId,
        "cuisine_id": cuisineId,
        "category_id": categoryId,
        "time_slots": timeSlots,
        "food_preparation_time": foodPreparationTime,
        "preorder_prepration_time": preorderPreprationTime,
        "is_signature_food": isSignatureFood,
        "is_veg": isVeg,
        "is_available": isAvailable,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "media": media.map((x) => x.toJson()).toList(),
      };
}
