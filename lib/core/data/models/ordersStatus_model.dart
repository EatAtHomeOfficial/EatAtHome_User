import 'package:json_annotation/json_annotation.dart';

part 'ordersStatus_model.g.dart';

@JsonSerializable()
class OrderStatus {
  OrderStatus({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final List<Datum>? data;
  final String? message;

  factory OrderStatus.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStatusToJson(this);
}

@JsonSerializable()
class Datum {
  Datum({
    required this.id,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.customFields,
  });

  final int? id;
  final String? status;
  final String? priority;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @JsonKey(name: 'custom_fields')
  final List<dynamic>? customFields;

  factory Datum.fromJson(Map<String, dynamic> json) => _$DatumFromJson(json);

  Map<String, dynamic> toJson() => _$DatumToJson(this);
}
