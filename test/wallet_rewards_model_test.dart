import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/core/data/models/wallet_rewards_model.dart';

void main() {
  test('parses supplied wallet response and preserves conversion rules', () {
    final wallet = WalletRewards.fromJson({
      'reward_points': 0,
      'points_value_inr': 0.0,
      'point_to_inr_rate': 1.01,
      'referral_code': 'EAT01321',
      'referral_url': 'https://eatathome.in/register?ref=EAT01321',
      'total_friends_referred': 0,
      'is_system_enabled': true,
      'min_order_to_redeem': 10.0,
      'max_points_per_order': 20,
      'recent_transactions': [],
    });
    expect(wallet.rewardPoints, 0);
    expect(wallet.pointsValueInr, 0);
    expect(wallet.pointToInrRate, 1.01);
    expect(wallet.minOrderToRedeem, 10);
    expect(wallet.maxPointsPerOrder, 20);
    expect(wallet.referralCode, 'EAT01321');
    expect(wallet.isSystemEnabled, isTrue);
    expect(wallet.recentTransactions, isEmpty);
  });

  test('handles numeric strings, disabled rewards and transaction entries', () {
    final wallet = WalletRewards.fromJson({
      'reward_points': '40',
      'points_value_inr': '40.40',
      'is_system_enabled': false,
      'recent_transactions': [
        null,
        {'description': 'Referral reward', 'points': 20}
      ],
    });
    expect(wallet.rewardPoints, 40);
    expect(wallet.pointsValueInr, 40.40);
    expect(wallet.isSystemEnabled, isFalse);
    expect(wallet.referralCode, isEmpty);
    expect(wallet.recentTransactions.single['points'], 20);
  });
}
