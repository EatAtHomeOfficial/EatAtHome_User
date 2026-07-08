// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscriptionDetail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionDetail _$SubscriptionDetailFromJson(Map<String, dynamic> json) =>
    SubscriptionDetail(
      status: json['status'] as String?,
      data: json['data'] == null
          ? null
          : Data.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SubscriptionDetailToJson(SubscriptionDetail instance) =>
    <String, dynamic>{
      'status': instance.status,
      'data': instance.data,
    };

Data _$DataFromJson(Map<String, dynamic> json) => Data(
      meals: (json['meals'] as List<dynamic>?)
          ?.map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList(),
      durationOptions: (json['duration_options'] as List<dynamic>?)
          ?.map((e) => DurationOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DataToJson(Data instance) => <String, dynamic>{
      'meals': instance.meals,
      'duration_options': instance.durationOptions,
    };

DurationOption _$DurationOptionFromJson(Map<String, dynamic> json) =>
    DurationOption(
      id: (json['Id'] as num?)?.toInt(),
      value: json['value'] as String?,
      label: json['label'] as String?,
      minDays: (json['min_days'] as num?)?.toInt(),
      maxDays: (json['max_days'] as num?)?.toInt(),
      requiredWeekdays: (json['required_weekdays'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DurationOptionToJson(DurationOption instance) =>
    <String, dynamic>{
      'Id': instance.id,
      'value': instance.value,
      'label': instance.label,
      'min_days': instance.minDays,
      'max_days': instance.maxDays,
      'required_weekdays': instance.requiredWeekdays,
    };

Meal _$MealFromJson(Map<String, dynamic> json) => Meal(
      type: _stringFromJson(json['type']),
      name: _stringFromJson(json['name']),
      menu: (json['menu'] as List<dynamic>?)
          ?.map((e) => Menu.fromJson(e as Map<String, dynamic>))
          .toList(),
      price: _stringFromJson(json['price']),
      priceNonVeg: json['price_non_veg'] as String?,
    );

Map<String, dynamic> _$MealToJson(Meal instance) => <String, dynamic>{
      'type': instance.type,
      'name': instance.name,
      'menu': instance.menu,
      'price': instance.price,
      'price_non_veg': instance.priceNonVeg,
    };

Menu _$MenuFromJson(Map<String, dynamic> json) => Menu(
      id: _stringFromJson(json['id']),
      day: _stringFromJson(json['day']),
      name: _stringFromJson(json['name']),
      image: json['image'],
      isVeg: _boolFromJson(json['is_veg']),
      mainDish: _stringFromJson(json['main_dish']),
      sideDish: _stringFromJson(json['side_dish']),
      calories: json['calories'],
      daysnumber: _stringFromJson(json['daysnumber']),
      chutneys: _stringFromJson(json['chutneys']),
    );

Map<String, dynamic> _$MenuToJson(Menu instance) => <String, dynamic>{
      'id': instance.id,
      'day': instance.day,
      'name': instance.name,
      'image': instance.image,
      'main_dish': instance.mainDish,
      'side_dish': instance.sideDish,
      'daysnumber': instance.daysnumber,
      'chutneys': instance.chutneys,
      'is_veg': instance.isVeg,
      'calories': instance.calories,
    };
