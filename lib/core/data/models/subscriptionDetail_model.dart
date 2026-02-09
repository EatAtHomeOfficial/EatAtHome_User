import 'package:json_annotation/json_annotation.dart';

part 'subscriptionDetail_model.g.dart';

@JsonSerializable()
class SubscriptionDetail {
  SubscriptionDetail({
    required this.status,
    required this.data,
  });

  final String? status;
  final Data? data;

  factory SubscriptionDetail.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionDetailFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionDetailToJson(this);
}

@JsonSerializable()
class Data {
  Data({
    required this.meals,
    required this.durationOptions,
  });

  final List<Meal>? meals;

  @JsonKey(name: 'duration_options')
  final List<DurationOption>? durationOptions;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  Map<String, dynamic> toJson() => _$DataToJson(this);
}

@JsonSerializable()
class DurationOption {
  DurationOption({
    required this.id,
    required this.value,
    required this.label,
    required this.minDays,
    required this.maxDays,
    required this.requiredWeekdays,
  });

  @JsonKey(name: 'Id')
  final int? id;
  final String? value;
  final String? label;

  @JsonKey(name: 'min_days')
  final int? minDays;

  @JsonKey(name: 'max_days')
  final int? maxDays;

  @JsonKey(name: 'required_weekdays')
  final int? requiredWeekdays;

  factory DurationOption.fromJson(Map<String, dynamic> json) =>
      _$DurationOptionFromJson(json);

  Map<String, dynamic> toJson() => _$DurationOptionToJson(this);
}

@JsonSerializable()
class Meal {
  Meal({
    required this.type,
    required this.name,
    required this.menu,
    required this.price,
  });

  final String? type;
  final String? name;
  final List<Menu>? menu;
  final String? price;

  factory Meal.fromJson(Map<String, dynamic> json) => _$MealFromJson(json);

  Map<String, dynamic> toJson() => _$MealToJson(this);
}

@JsonSerializable()
class Menu {
  Menu({
    required this.id,
    required this.day,
    required this.name,
    required this.image,
    required this.isVeg,
    required this.calories,
    required this.daysnumber,
    required this.chutneys,
  });

  final String? id;
  final String? day;
  final String? name;
  final dynamic image;
  final String? daysnumber;
  final String? chutneys;

  @JsonKey(name: 'is_veg')
  final bool? isVeg;
  final dynamic calories;

  factory Menu.fromJson(Map<String, dynamic> json) => _$MenuFromJson(json);

  Map<String, dynamic> toJson() => _$MenuToJson(this);
}
