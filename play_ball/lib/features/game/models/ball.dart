import 'package:flutter/material.dart';

class Ball {
  Offset position;
  Offset velocity;
  final double radius;
  final Color color;

  Ball({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.color,
  });
}

