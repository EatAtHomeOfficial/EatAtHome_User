class KitchenList {
  KitchenList({
    required this.data,
  });

  // final bool? success;
  final List<Datum> data;

  factory KitchenList.fromJson(Map<String, dynamic> json) {
    return KitchenList(
      data: json["data"] == null
          ? []
          : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );
    
  }

  Map<String, dynamic> toJson() => {
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class Datum {
  Datum({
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
    required this.isOpen,
    required this.isVeg,
    required this.customRate,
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
  final bool? availableForDelivery;

  final String? isOpen;
  final String? isVeg;
  final String? customRate;

  final String? rate;
  final List<Media> media;

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      address: json["address"],
      latitude: json["latitude"],
      longitude: json["longitude"],
      city: json["city"],
      closed: json["closed"],
      active: json["active"],
      availableForDelivery: json["available_for_delivery"],
      isOpen: json["is_open"],
      isVeg: json["is_veg"],
      customRate: json["custom_rate"],
      rate: json["rate"],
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
        "closed": closed,
        "active": active,
        "available_for_delivery": availableForDelivery,
        "is_open": isOpen,
        "is_veg": isVeg,
        "custom_rate": customRate,
        "rate": rate,
        "media": media.map((x) => x.toJson()).toList(),
      };
}

class Media {
  Media({
    required this.id,
    required this.url,
    required this.thumb,
    required this.icon,
  });

  final int? id;

  final String? url;
  final String? thumb;
  final String? icon;

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json["id"],
      url: json["url"],
      thumb: json["thumb"],
      icon: json["icon"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "url": url,
        "thumb": thumb,
        "icon": icon,
      };
}
