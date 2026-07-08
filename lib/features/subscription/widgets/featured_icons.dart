import 'package:flutter/material.dart';

class FeaturesWidget extends StatelessWidget {
  const FeaturesWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = [
      FeatureItem(
        icon: "assets/img/subscription/sub_feature_01.png",
        title: "Hygienic",
        subtitle: "Kitchen",
      ),
      FeatureItem(
        icon: "assets/img/subscription/sub_feature_02.png",
        title: "On-time",
        subtitle: "Delivery",
      ),
      FeatureItem(
        icon: "assets/img/subscription/sub_feature_03.png",
        title: "No Preservatives",
        subtitle: "Added",
      ),
      FeatureItem(
        icon: "assets/img/subscription/sub_feature_04.png",
        title: "Loved by",
        subtitle: "Thousands",
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        final tileWidth = isCompact
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth / items.length;

        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 78),
          decoration: BoxDecoration(
            color: const Color(0xffF9F7F2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
            child: isCompact
                ? Wrap(
                    spacing: 0,
                    runSpacing: 8,
                    children: items
                        .map((item) => SizedBox(
                              width: tileWidth,
                              child: _FeatureTile(item: item),
                            ))
                        .toList(),
                  )
                : Row(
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
                                height: 42,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Image.asset(
            item.icon,
            width: 28,
            height: 28,
            color: const Color(0xff5E7F29),
            colorBlendMode: BlendMode.srcIn,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    color: Color(0xff2E2E2E),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    color: Color(0xff2E2E2E),
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureItem {
  final String icon;
  final String title;
  final String subtitle;

  FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
