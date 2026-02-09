class ProfileResponse {
  ProfileResponse({
    required this.success,
    required this.data,
    required this.message,
  });

  final bool? success;
  final ProfileData? data;
  final String? message;

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : ProfileData.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.toJson(),
      'message': message,
    };
  }
}

class ProfileData {
  ProfileData({
    required this.id,
    required this.name,
    required this.email,
    required this.apiToken,
    required this.deviceToken,
    required this.emailVerified,
    required this.smsVerified,
    required this.verificationCode,
    required this.verificationSendTime,
    required this.stripeId,
    required this.cardBrand,
    required this.cardLastFour,
    required this.trialEndsAt,
    required this.braintreeId,
    required this.paypalEmail,
    required this.latitude,
    required this.longitude,
    required this.country,
    required this.bankName,
    required this.bankCustomerName,
    required this.bankAccountId,
    required this.bankIfsc,
    required this.isVerified,
    required this.restoreid,
    required this.isDeleted,
    required this.isTestUser,
    required this.isProfileComplete,
    required this.createdAt,
    required this.updatedAt,
    required this.customFields,
    required this.hasMedia,
    required this.media,
  });

  final int? id;
  final String? name;
  final String? email;
  final String? apiToken;
  final String? deviceToken;
  final String? emailVerified;
  final String? smsVerified;
  final String? verificationCode;
  final String? verificationSendTime;
  final String? stripeId;
  final String? cardBrand;
  final String? cardLastFour;
  final String? trialEndsAt;
  final String? braintreeId;
  final String? paypalEmail;
  final String? latitude;
  final String? longitude;
  final String? country;
  final String? bankName;
  final String? bankCustomerName;
  final String? bankAccountId;
  final String? bankIfsc;
  final String? isVerified;
  final String? restoreid;
  final String? isDeleted;
  final String? isTestUser;
  final String? isProfileComplete;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, CustomField>? customFields;
  final bool? hasMedia;
  final List<dynamic>? media;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    Map<String, CustomField>? customFieldsMap;
    if (json['custom_fields'] != null) {
      customFieldsMap = <String, CustomField>{};
      (json['custom_fields'] as Map<String, dynamic>).forEach((key, value) {
        customFieldsMap![key] =
            CustomField.fromJson(value as Map<String, dynamic>);
      });
    }

    return ProfileData(
      id: json['id'] as int?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      apiToken: json['api_token'] as String?,
      deviceToken: json['device_token'] as String?,
      emailVerified: json['email_verified'] as String?,
      smsVerified: json['sms_verified'] as String?,
      verificationCode: json['verification_code'] as String?,
      verificationSendTime: json['verification_send_time'] as String?,
      stripeId: json['stripe_id'] as String?,
      cardBrand: json['card_brand'] as String?,
      cardLastFour: json['card_last_four'] as String?,
      trialEndsAt: json['trial_ends_at'] as String?,
      braintreeId: json['braintree_id'] as String?,
      paypalEmail: json['paypal_email'] as String?,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      country: json['country'] as String?,
      bankName: json['bank_name'] as String?,
      bankCustomerName: json['bank_customer_name'] as String?,
      bankAccountId: json['bank_account_id'] as String?,
      bankIfsc: json['bank_ifsc'] as String?,
      isVerified: json['is_verified'] as String?,
      restoreid: json['restoreid'] as String?,
      isDeleted: json['is_deleted'] as String?,
      isTestUser: json['is_test_user'] as String?,
      isProfileComplete: json['is_profile_complete'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      customFields: customFieldsMap,
      hasMedia: json['has_media'] as bool?,
      media: json['media'] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic>? customFieldsJson;
    if (customFields != null) {
      customFieldsJson = <String, dynamic>{};
      customFields!.forEach((key, value) {
        customFieldsJson![key] = value.toJson();
      });
    }

    return {
      'id': id,
      'name': name,
      'email': email,
      'api_token': apiToken,
      'device_token': deviceToken,
      'email_verified': emailVerified,
      'sms_verified': smsVerified,
      'verification_code': verificationCode,
      'verification_send_time': verificationSendTime,
      'stripe_id': stripeId,
      'card_brand': cardBrand,
      'card_last_four': cardLastFour,
      'trial_ends_at': trialEndsAt,
      'braintree_id': braintreeId,
      'paypal_email': paypalEmail,
      'latitude': latitude,
      'longitude': longitude,
      'country': country,
      'bank_name': bankName,
      'bank_customer_name': bankCustomerName,
      'bank_account_id': bankAccountId,
      'bank_ifsc': bankIfsc,
      'is_verified': isVerified,
      'restoreid': restoreid,
      'is_deleted': isDeleted,
      'is_test_user': isTestUser,
      'is_profile_complete': isProfileComplete,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'custom_fields': customFieldsJson,
      'has_media': hasMedia,
      'media': media,
    };
  }
}

class CustomField {
  CustomField({
    required this.value,
    required this.view,
    required this.name,
  });

  final dynamic value;
  final String? view;
  final String? name;

  factory CustomField.fromJson(Map<String, dynamic> json) {
    return CustomField(
      value: json['value'],
      view: json['view'] as String?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'view': view,
      'name': name,
    };
  }
}
