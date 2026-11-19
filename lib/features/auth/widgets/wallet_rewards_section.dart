import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/notification_helper.dart';
import '../../../core/controllers/profile_controller.dart';
import '../../../core/data/models/wallet_rewards_model.dart';
import '../../../core/utils/currency_helper.dart';

class WalletRewardsSection extends StatelessWidget {
  const WalletRewardsSection({Key? key, required this.controller})
      : super(key: key);
  final ProfileController controller;
  static const orange = Color(0xFFFF710B);
  static const muted = Color(0xFF96918A);

  String number(num value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(2);

  Widget card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF0E7DB)),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 12,
                  offset: Offset(0, 4))
            ]),
        child: child,
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(children: [
          const Expanded(
              child: Text('WALLET & REWARDS',
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.7,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600))),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFEBD5),
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('✧ Home Food Perks',
                  style: TextStyle(color: orange, fontSize: 10))),
        ]),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoadingRewards.value)
            return card(const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: orange))));
          if (controller.rewardsError.value.isNotEmpty)
            return card(Column(children: [
              Text(controller.rewardsError.value, textAlign: TextAlign.center),
              TextButton(
                  onPressed: controller.fetchWalletRewards,
                  child: const Text('Retry'))
            ]));
          final rewards = controller.walletRewards.value;
          if (rewards == null) return const SizedBox.shrink();
          return Column(children: [
            _balance(context, rewards),
            _referral(context, rewards),
            card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                    child: Text('Recent Point Transactions',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600))),
                IconButton(
                    tooltip: 'Refresh rewards',
                    onPressed: controller.fetchWalletRewards,
                    icon: const Icon(Icons.refresh, size: 18, color: muted))
              ]),
              if (rewards.recentTransactions.isEmpty)
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFAF8F4),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Row(children: [
                      Icon(Icons.receipt_long_outlined,
                          color: Color(0xFFD7BF88), size: 22),
                      SizedBox(width: 10),
                      Expanded(
                          child: Text('No recent point transactions yet',
                              style: TextStyle(fontSize: 12, color: muted)))
                    ]))
              else
                ...rewards.recentTransactions
                    .map((transaction) => _transaction(transaction)),
            ])),
          ]);
        }),
        const SizedBox(height: 4),
      ]);

  Widget _balance(BuildContext context, WalletRewards rewards) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFFF9609), Color(0xFFF45D27)]),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x20F45D27),
                  blurRadius: 12,
                  offset: Offset(0, 5))
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.stars_rounded, color: Color(0xFFFFE2AA), size: 19),
            const SizedBox(width: 6),
            const Expanded(
                child: Text('Reward Points Balance',
                    style: TextStyle(color: Colors.white, fontSize: 12))),
            TextButton(
                style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: orange,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    minimumSize: const Size(0, 28)),
                onPressed: !rewards.isSystemEnabled
                    ? null
                    : () => showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                                title: const Text('Reward redemption'),
                                content: Text(
                                    'Minimum order: INR ${rewards.minOrderToRedeem.toStringAsFixed(2)}\nMaximum ${number(rewards.maxPointsPerOrder)} points per order.\n1 point = INR ${rewards.pointToInrRate.toStringAsFixed(2)}'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Got it'))
                                ])),
                child: Text(
                    rewards.isSystemEnabled ? 'Redemption info' : 'Unavailable',
                    style: const TextStyle(fontSize: 10))),
          ]),
          const SizedBox(height: 12),
          Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${number(rewards.rewardPoints)} pts',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w600)),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(15)),
                    child: CurrencyAmount(
                        amount: rewards.pointsValueInr.toStringAsFixed(2),
                        iconSize: 12,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12))),
              ]),
          const Divider(color: Colors.white24, height: 24),
          Wrap(spacing: 20, runSpacing: 6, children: [
            Text('1 pt = INR ${rewards.pointToInrRate.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 11)),
            Text('Max ${number(rewards.maxPointsPerOrder)} pts/order',
                style: const TextStyle(color: Colors.white, fontSize: 11)),
            Text(
                'Min order to redeem: INR ${rewards.minOrderToRedeem.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 11)),
          ]),
          if (!rewards.isSystemEnabled)
            const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text('Rewards are currently unavailable.',
                    style: TextStyle(color: Colors.white, fontSize: 12))),
        ]),
      );

  Widget _referral(BuildContext context, WalletRewards rewards) =>
      card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFFFEED3),
              child: Icon(Icons.card_giftcard, size: 18, color: orange)),
          const SizedBox(width: 10),
          const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Refer & Earn',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text('Invite friends with your referral link',
                    style: TextStyle(fontSize: 10, color: muted))
              ])),
          Builder(
              builder: (buttonContext) => TextButton.icon(
                  onPressed: !rewards.isSystemEnabled ||
                          rewards.referralUrl.isEmpty
                      ? null
                      : () async {
                          final box =
                              buttonContext.findRenderObject() as RenderBox?;
                          try {
                            await Share.share(
                                'Join me on Home Food! ${rewards.referralUrl}',
                                sharePositionOrigin: box == null
                                    ? null
                                    : box.localToGlobal(Offset.zero) &
                                        box.size);
                          } catch (_) {
                            if (context.mounted) {
                              NotificationHelper.show(
                                '',
                                'Could not open sharing. Please try again.',
                                isError: true,
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.share_outlined, size: 13),
                  label: const Text('Share', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(foregroundColor: orange))),
        ]),
        const SizedBox(height: 12),
        Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: const Color(0xFFFAF8F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0E7DB))),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Your Referral Code',
                        style: TextStyle(fontSize: 10, color: muted)),
                    const SizedBox(height: 5),
                    SelectableText(
                        rewards.referralCode.isEmpty
                            ? 'Unavailable'
                            : rewards.referralCode,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600))
                  ])),
              TextButton.icon(
                  onPressed: rewards.referralCode.isEmpty
                      ? null
                      : () async {
                          await Clipboard.setData(
                              ClipboardData(text: rewards.referralCode));
                          if (context.mounted) {
                            NotificationHelper.show(
                              'Done',
                              'Referral code copied',
                            );
                          }
                        },
                  icon: const Icon(Icons.copy, size: 13),
                  label: const Text('Copy', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(foregroundColor: orange)),
            ])),
        const SizedBox(height: 12),
        Text('Friends referred: ${rewards.totalFriendsReferred}',
            style: const TextStyle(fontSize: 11, color: muted)),
      ]));

  Widget _transaction(Map<String, dynamic> data) {
    final title = data['description'] ?? data['type'] ?? 'Reward transaction';
    final points = data['points'] ?? data['reward_points'];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.receipt_long_outlined, color: orange),
      title: Text(title.toString(), style: const TextStyle(fontSize: 12)),
      subtitle: data['created_at'] == null
          ? null
          : Text(data['created_at'].toString(),
              style: const TextStyle(fontSize: 10, color: muted)),
      trailing: points == null
          ? null
          : Text('$points pts',
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
