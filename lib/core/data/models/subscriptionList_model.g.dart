// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscriptionList_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionList _$SubscriptionListFromJson(Map<String, dynamic> json) =>
    SubscriptionList(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : Data.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$SubscriptionListToJson(SubscriptionList instance) =>
    <String, dynamic>{
      'success': instance.success,
      'data': instance.data,
      'message': instance.message,
    };

Data _$DataFromJson(Map<String, dynamic> json) => Data(
      planType: (json['plan_type'] as List<dynamic>?)
          ?.map((e) => PlanType.fromJson(e as Map<String, dynamic>))
          .toList(),
      banner: json['banner'] as String?,
    );

Map<String, dynamic> _$DataToJson(Data instance) => <String, dynamic>{
      'plan_type': instance.planType,
      'banner': instance.banner,
    };

PlanType _$PlanTypeFromJson(Map<String, dynamic> json) => PlanType(
      planId: (json['Plan_id'] as num?)?.toInt(),
      planName: json['plan_name'] as String?,
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      durationDays: (json['duration_days'] as num?)?.toInt(),
      isEnabled: json['is_enabled'] as bool?,
    );

Map<String, dynamic> _$PlanTypeToJson(PlanType instance) => <String, dynamic>{
      'Plan_id': instance.planId,
      'plan_name': instance.planName,
      'description': instance.description,
      'price': instance.price,
      'duration_days': instance.durationDays,
      'is_enabled': instance.isEnabled,
    };
