import 'package:flutter/material.dart';

class Paddle {
  Offset position;
  final Size size;
  final Color color;

  Paddle({
    required this.position,
    required this.size,
    required this.color,
  });

  Rect get rect => Rect.fromCenter(
        center: position,
        width: size.width,
        height: size.height,
      );
}

