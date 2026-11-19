import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/controllers/cart_controller.dart';
import '../../../core/utils/currency_helper.dart';

class CartRewardsCard extends StatelessWidget {
  const CartRewardsCard({Key? key, required this.controller}) : super(key: key);
  final CartController controller;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(child: Obx(() {
        final summary = controller.rewardSummary.value;
        if (summary == null) return const SizedBox.shrink();
        final applied = (summary.appliedPoints ?? 0) > 0;
        final enabled = summary.isSystemEnabled == true;
        final busy =
            controller.isUpdatingRewards.value || controller.isLoading.value;
        final canApply = enabled &&
            summary.canRedeem == true &&
            (summary.availablePoints ?? 0) > 0;
        final value =
            (summary.availablePoints ?? 0) * (summary.pointToInrRate ?? 0);
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFFF4DF), Color(0xFFFFFCF7)]),
              border: Border.all(color: const Color(0xFFFFDFBB)),
              borderRadius: BorderRadius.circular(20)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const CircleAvatar(
                  backgroundColor: Color(0xFFFFE4BE),
                  child: Icon(Icons.account_balance_wallet_outlined,
                      color: Color(0xFFFF710B))),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Wallet & Rewards',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${summary.availablePoints ?? 0} points available',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54)),
                    CurrencyAmount(
                        amount: value.toStringAsFixed(2),
                        iconSize: 13,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                  ])),
              if (busy)
                const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else
                Checkbox(
                  value: applied,
                  activeColor: const Color(0xFFFF710B),
                  onChanged: controller.rewardsNeedRefresh.value ||
                          (!applied && !canApply)
                      ? null
                      : (checked) =>
                          controller.setRewardsApplied(checked == true),
                ),
            ]),
            const SizedBox(height: 10),
            if (applied)
              Wrap(spacing: 4, children: [
                Text('${summary.appliedPoints} points applied • Saved ',
                    style: const TextStyle(
                        color: Color(0xFF009867), fontSize: 12)),
                CurrencyAmount(
                    amount: controller.rewardDiscount.toStringAsFixed(2),
                    iconSize: 12,
                    style:
                        const TextStyle(color: Color(0xFF009867), fontSize: 12))
              ])
            else
              Text(
                  !enabled
                      ? 'Rewards are currently unavailable.'
                      : (summary.availablePoints ?? 0) == 0
                          ? 'Earn reward points to use on your next order.'
                          : canApply
                              ? 'Use reward points on this order. The maximum eligible amount will be applied.'
                              : 'Minimum order to redeem: INR ${(summary.minOrderRequired ?? 0).toStringAsFixed(2)}. Rewards are not eligible for this cart yet.',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            if (controller.rewardError.value.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(controller.rewardError.value,
                      style: const TextStyle(fontSize: 12, color: Colors.red))),
            if (controller.rewardsNeedRefresh.value)
              Row(children: [
                const Expanded(
                    child: Text('Refresh cart to confirm your reward balance.',
                        style: TextStyle(fontSize: 12))),
                TextButton(
                    onPressed: busy ? null : controller.fetchCart,
                    child: const Text('Retry'))
              ]),
          ]),
        );
      }));
}
