import '../../utils/helpers.dart';

class KitchenDetail {
  KitchenDetail({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final Data? data;
  final String? message;

  factory KitchenDetail.fromJson(Map<String, dynamic> json) {
    return KitchenDetail(
      success: json["success"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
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
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.adminCommission,
    required this.deliveryFee,
    required this.deliveryRange,
    required this.defaultTax,
    required this.closed,
    required this.kitchenCharge,
    required this.active,
    required this.isOpen,
    required this.isVeg,
    required this.customRate,
    required this.preprationTime,
    required this.rate,
    required this.media,
    required this.restaurantDistance,
    required this.averagePrice,
    required this.categoryFormat,
  });

  final int? id;
  final String? name;
  final String? description;
  final String? address;
  final String? latitude;
  final String? longitude;
  final int? adminCommission;
  final int? deliveryFee;
  final int? deliveryRange;
  final int? defaultTax;
  final String? closed;
  final int? kitchenCharge;
  final bool? active;
  final String? isOpen;
  final String? isVeg;
  final String? customRate;
  final String? preprationTime;
  final String? rate;
  final List<Media> media;
  final String? restaurantDistance;
  final String? averagePrice;
  final List<CategoryFormat> categoryFormat;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      address: json["address"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      adminCommission:  safeParse<int>(json, 'admin_commission', defaultValue: 0) , //json["admin_commission"]
      deliveryFee:safeParse<int>(json, 'delivery_fee', defaultValue: 0) ,// json["delivery_fee"],
      deliveryRange:safeParse<int>(json, 'delivery_range', defaultValue: 0) ,// json["delivery_range"],
      defaultTax:safeParse<int>(json, 'default_tax', defaultValue: 0),//  json["default_tax"],
      closed: json["closed"],
      kitchenCharge:safeParse<int>(json, 'kitchen_charge', defaultValue: 0),// json["kitchen_charge"],
      active: json["active"],
      isOpen: json["is_open"],
      isVeg: json["is_veg"],
      customRate: json["custom_rate"],
      preprationTime: json["prepration_time"],
      rate: json["rate"],
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      restaurantDistance: json["restaurant_distance"],
      averagePrice: json["average_price"],
      categoryFormat: json["category_format"] == null
          ? []
          : List<CategoryFormat>.from(
              json["category_format"]!.map((x) => CategoryFormat.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "admin_commission": adminCommission,
        "delivery_fee": deliveryFee,
        "delivery_range": deliveryRange,
        "default_tax": defaultTax,
        "closed": closed,
        "kitchen_charge": kitchenCharge,
        "active": active,
        "is_open": isOpen,
        "is_veg": isVeg,
        "custom_rate": customRate,
        "prepration_time": preprationTime,
        "rate": rate,
        "media": media.map((x) => x.toJson()).toList(),
        "restaurant_distance": restaurantDistance,
        "average_price": averagePrice,
        "category_format": categoryFormat.map((x) => x.toJson()).toList(),
      };
}

class CategoryFormat {
  CategoryFormat({
    required this.categoryId,
    required this.priority,
    required this.isAvailable,
  });

  final String? categoryId;
  final String? priority;
  final String? isAvailable;

  factory CategoryFormat.fromJson(Map<String, dynamic> json) {
    return CategoryFormat(
      categoryId: json["category_id"],
      priority: json["priority"],
      isAvailable: json["is_available"],
    );
  }

  Map<String, dynamic> toJson() => {
        "category_id": categoryId,
        "priority": priority,
        "is_available": isAvailable,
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