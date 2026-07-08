import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class KitchenCardShimmer extends StatelessWidget {
  const KitchenCardShimmer({key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 340,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
