import '../../utils/helpers.dart';

class KitchenDetailfromCategory {
  KitchenDetailfromCategory({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final Data? data;
  final String? message;

  factory KitchenDetailfromCategory.fromJson(Map<String, dynamic> json, String categoryId) {
    return KitchenDetailfromCategory(
      success: json["success"],
      data: json["data"] == null ? null : Data.fromJson(json["data"], categoryId),
      message: json["message"],
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
        "message": message,
      };
}

class Data {
  Data({
    required this.foods,
  });

  final List<The9> foods;

  factory Data.fromJson(Map<String, dynamic> json, String categoryId) {
    return Data(
      foods: json[categoryId] == null ? [] : List<The9>.from(json[categoryId]!.map((x) => The9.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "foods": foods.map((x) => x.toJson()).toList(),
      };
}

class The9 {
  The9({
    required this.id,

    required this.name,
     required this.standards,
    required this.price,
    required this.discountPrice,
    required this.description,
    required this.ingredients,
    required this.packageItemsCount,
    required this.weight,
    required this.unit,
    required this.featured,
    required this.deliverable,
    required this.restaurantId,
    required this.cuisineId,
    required this.categoryId,
    required this.foodPreparationTime,
    required this.preorderPreprationTime,
    required this.everyday,
    required this.daywise,
    required this.days,
    required this.isSignatureFood,
    required this.isVeg,
    required this.isAvailable,
    required this.isFavorite,
    required this.enjoy,
    required this.dayDuration,
    required this.media,
    required this.cartQuantity,
  });

  final int? id;
  final String? name;
   final String? standards;

  final String? price;
  final String? discountPrice;
  final String? description;
  final dynamic ingredients;
  final int? packageItemsCount;
  final String? weight;
  final String? unit;
  final bool? featured;
  final bool? deliverable;
  final int? restaurantId;
  final String? cuisineId;
  final String? categoryId;
  final String? foodPreparationTime;
  final String? preorderPreprationTime;
  final String? everyday;
  final String? daywise;
  final String? days;
  final String? isSignatureFood;
  final String? isVeg;
  final String? isAvailable;
  final int? isFavorite;
  final String? enjoy;
  final String? dayDuration;

  final List<Media> media;
  final int? cartQuantity;

  factory The9.fromJson(Map<String, dynamic> json) {
    return The9(
      id: json["id"],
      name: json["name"],
      standards: json["standards"],
      price: json["price"].toString(),
      discountPrice: json["discount_price"],
      description: json["description"],
      ingredients: json["ingredients"],
      packageItemsCount:safeParse<int>(json, 'package_items_count', defaultValue: 0), //json["package_items_count"],
      weight: json["weight"].toString(),
      unit: json["unit"],
      featured: json["featured"],
      deliverable: json["deliverable"],
      restaurantId: json["restaurant_id"],
      cuisineId: json["cuisine_id"],
      categoryId: json["category_id"],
      foodPreparationTime: json["food_preparation_time"],
      preorderPreprationTime: json["preorder_prepration_time"],
      everyday: json["everyday"],
      daywise: json["daywise"],
      days: json["days"],
      isSignatureFood: json["is_signature_food"],
      isVeg: json["is_veg"],
      isAvailable: json["is_available"],
      isFavorite: json["is_favorite"],
      enjoy: json["enjoy"],
      dayDuration: json["day_duration"],
      media: json["media"] == null ? [] : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      cartQuantity: json["cart_quantity"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    
        "price": price,
        "discount_price": discountPrice,
        "description": description,
        "ingredients": ingredients,
        "package_items_count": packageItemsCount,
        "weight": weight,
        "unit": unit,
        "featured": featured,
        "deliverable": deliverable,
        "restaurant_id": restaurantId,
        "cuisine_id": cuisineId,
        "category_id": categoryId,
        "food_preparation_time": foodPreparationTime,
        "preorder_prepration_time": preorderPreprationTime,
        "everyday": everyday,
        "daywise": daywise,
        "days": days,
        "is_signature_food": isSignatureFood,
        "is_veg": isVeg,
        "is_available": isAvailable,
  
        "is_favorite": isFavorite,
        "enjoy": enjoy,
        "day_duration": dayDuration,
        
        "media": media.map((x) => x.toJson()).toList(),
        "cart_quantity": cartQuantity,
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

