import 'package:flutter/material.dart';

class HalfColoredIcon extends StatelessWidget {
  final IconData? icon;
  final double? size;
  final Color? color;

  HalfColoredIcon({
    this.icon,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          colors: [color!.withOpacity(0.0), color!],
          stops: [0.5, 0.5],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(bounds);
      },
      blendMode: BlendMode.srcATop,
      child: Icon(
        icon,
        size: size,
        color: Colors.grey,
      ),
    );
  }
}
