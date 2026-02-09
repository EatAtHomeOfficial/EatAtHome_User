import 'package:json_annotation/json_annotation.dart';

part 'subscriptionList_model.g.dart';

@JsonSerializable()
class SubscriptionList {
    SubscriptionList({
        required this.success,
        required this.data,
        required this.message,
    });

    final bool? success;
    final Data? data;
    final String? message;

    factory SubscriptionList.fromJson(Map<String, dynamic> json) => _$SubscriptionListFromJson(json);

    Map<String, dynamic> toJson() => _$SubscriptionListToJson(this);

}

@JsonSerializable()
class Data {
    Data({
        required this.planType,
        required this.banner,
    });

    @JsonKey(name: 'plan_type') 
    final List<PlanType>? planType;
    final String? banner;

    factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

    Map<String, dynamic> toJson() => _$DataToJson(this);

}

@JsonSerializable()
class PlanType {
    PlanType({
        required this.planId,
        required this.planName,
        required this.description,
        required this.price,
        required this.durationDays,
        required this.isEnabled,
    });

    @JsonKey(name: 'Plan_id') 
    final int? planId;

    @JsonKey(name: 'plan_name') 
    final String? planName;
    final String? description;
    final double? price;

    @JsonKey(name: 'duration_days') 
    final int? durationDays;

    @JsonKey(name: 'is_enabled') 
    final bool? isEnabled;

    factory PlanType.fromJson(Map<String, dynamic> json) => _$PlanTypeFromJson(json);

    Map<String, dynamic> toJson() => _$PlanTypeToJson(this);

}
