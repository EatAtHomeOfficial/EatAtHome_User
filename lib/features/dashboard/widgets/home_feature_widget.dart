import 'package:flutter/material.dart';

import '../views/home_screen.dart' show FeatureItem;

class HomeFeaturesWidget extends StatelessWidget {
  final List<FeatureItem> items;

  const HomeFeaturesWidget({
    key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      // padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          items.length,
          (index) => Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _FeatureTile(item: items[index]),
                ),
                if (index != items.length - 1)
                  Container(
                    width: 1,
                    height: 22,
                    color: const Color(0xffE7E7E7),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final FeatureItem item;

  const _FeatureTile({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          item.icon,
          width: 18,
          height: 18,
        ),
        // const SizedBox(width: 6),
        Flexible(
          child: Text(
            item.title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
