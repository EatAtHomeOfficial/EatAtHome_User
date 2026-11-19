class WalletRewards {
  WalletRewards.fromJson(Map<String, dynamic> json)
      : rewardPoints = _number(json['reward_points']),
        pointsValueInr = _number(json['points_value_inr']),
        pointToInrRate = _number(json['point_to_inr_rate']),
        referralCode = json['referral_code']?.toString() ?? '',
        referralUrl = json['referral_url']?.toString() ?? '',
        totalFriendsReferred = _number(json['total_friends_referred']).toInt(),
        isSystemEnabled = json['is_system_enabled'] == true ||
            json['is_system_enabled'] == 1 ||
            json['is_system_enabled'] == '1',
        minOrderToRedeem = _number(json['min_order_to_redeem']),
        maxPointsPerOrder = _number(json['max_points_per_order']),
        recentTransactions = json['recent_transactions'] is List
            ? (json['recent_transactions'] as List)
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
            : [];

  final num rewardPoints;
  final num pointsValueInr;
  final num pointToInrRate;
  final String referralCode;
  final String referralUrl;
  final int totalFriendsReferred;
  final bool isSystemEnabled;
  final num minOrderToRedeem;
  final num maxPointsPerOrder;
  final List<Map<String, dynamic>> recentTransactions;

  static num _number(dynamic value) =>
      value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
}
