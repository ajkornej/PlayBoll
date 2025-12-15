import 'package:flutter/material.dart';

class Target {
  final Offset position;
  final double radius;
  final int points;
  final Color color;
  final Size? size; // Для прямоугольных блоков

  Target({
    required this.position,
    required this.radius,
    required this.points,
    required this.color,
    this.size,
  });
}
