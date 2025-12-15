import 'package:flutter/material.dart';

class Obstacle {
  final Offset position;
  final Size size;
  final double rotation;

  Obstacle({
    required this.position,
    required this.size,
    this.rotation = 0,
  });
}

