class Offers {
  Offers({
    required this.data,
  });

  final List<Datum> data;

  factory Offers.fromJson(Map<String, dynamic> json) {
    return Offers(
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
    required this.media,
  });

  final List<Media> media;

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "media": media.map((x) => x.toJson()).toList(),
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
