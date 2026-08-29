import 'package:json_annotation/json_annotation.dart';

part 'address_model.g.dart';

@JsonSerializable()
class Addressmodel {
  Addressmodel({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final List<Datum>? data;
  final String? message;

  factory Addressmodel.fromJson(Map<String, dynamic> json) => _$AddressmodelFromJson(json);
  Map<String, dynamic> toJson() => _$AddressmodelToJson(this);
}

@JsonSerializable()
class Datum {
  Datum({
    required this.id,
    required this.description,
    required this.name,
    required this.addressConact,
    required this.addressType,
    required this.flatNumber,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.customFields,
  });

  final int? id;
  final dynamic description;
  final String? name;
  @JsonKey(name: 'address_conact')
  final String? addressConact;
  @JsonKey(name: 'address_type')
  final String? addressType;
  @JsonKey(name: 'flat_number')
  final String? flatNumber;
  final String? address;
  final double? latitude;
  final double? longitude;
  @JsonKey(name: 'is_default')
  final bool? isDefault;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'custom_fields')
  final List<dynamic>? customFields;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);
  Map<String, dynamic> toJson() => _$DatumToJson(this);

  // Convert to format used by HomeController
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': addressType,
        'fullAddress': address,
        'phone': addressConact,
        'flatHouse': flatNumber,
        'receiverName': name,
        'description': description ?? addressType,
        'isDefault': isDefault == true ? 1 : 0,
        'latitude': latitude,
        'longitude': longitude,
      };
}