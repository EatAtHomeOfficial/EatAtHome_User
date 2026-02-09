class OtpResponse {
    OtpResponse({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final Data? data;
    final String? message;

    factory OtpResponse.fromJson(Map<String, dynamic> json){ 
        return OtpResponse(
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
        required this.email,
        required this.apiToken,
        required this.deviceToken,
        required this.createdAt,
        required this.updatedAt,
        required this.customFields,

        required this.media,
    });

    final int? id;
    final String? name;
    final dynamic email;
    final String? apiToken;
    final String? deviceToken;
    
    // final String? isProfileComplete;
    final DateTime? createdAt;
    final DateTime? updatedAt;
 
    final List<dynamic> media;
    final CustomFields? customFields;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            id: json["id"],
            name: json["name"],
            email: json["email"],
            apiToken: json["api_token"],
            deviceToken: json["device_token"],
                        customFields: json["custom_fields"] == null ? null : CustomFields.fromJson(json["custom_fields"]),


            // isProfileComplete: json["is_profile_complete"],
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
            media: json["media"] == null ? [] : List<dynamic>.from(json["media"]!.map((x) => x)),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "api_token": apiToken,
        "device_token": deviceToken,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "media": media.map((x) => x).toList(),
    };

}

class CustomFields {
    CustomFields({
        required this.phone,
        required this.bio,
        required this.address,
      
    });

    final Address? phone;
    final Address? bio;
    final Address? address;
  

    factory CustomFields.fromJson(Map<String, dynamic> json){ 
        return CustomFields(
            phone: json["phone"] == null ? null : Address.fromJson(json["phone"]),
            bio: json["bio"] == null ? null : Address.fromJson(json["bio"]),
            address: json["address"] == null ? null : Address.fromJson(json["address"]),
         
        );
    }

    Map<String, dynamic> toJson() => {
        "phone": phone?.toJson(),
        "bio": bio?.toJson(),
        "address": address?.toJson(),
       
    };

}

class Address {
    Address({
        required this.value,
        required this.view,
        required this.name,
    });

    final String? value;
    final String? view;
    final String? name;

    factory Address.fromJson(Map<String, dynamic> json){ 
        return Address(
            value: json["value"],
            view: json["view"],
            name: json["name"],
        );
    }

    Map<String, dynamic> toJson() => {
        "value": value,
        "view": view,
        "name": name,
    };

}

