import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';

class AnimatedBall extends StatelessWidget {
  final AnimationController controller;

  const AnimatedBall({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final bounceValue = math.sin(controller.value * math.pi);
        final squashValue = 1.0 - (bounceValue * 0.15);
        final stretchValue = 1.0 + (bounceValue * 0.1);
        
        return Transform.translate(
          offset: Offset(0, -bounceValue * 30),
          child: Transform.scale(
            scaleX: squashValue,
            scaleY: stretchValue,
            child: child,
          ),
        );
      },
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [
              Color(0xFFFF9966),
              AppColors.primary,
              Color(0xFFCC4400),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.5),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Блик
            Positioned(
              top: 20,
              left: 25,
              child: Container(
                width: 30,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.6),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Полоски мяча
            Center(
              child: CustomPaint(
                size: const Size(120, 120),
                painter: BallLinesPainter(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BallLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Горизонтальная линия
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 5),
      -0.3,
      0.6,
      false,
      paint,
    );

    // Вертикальная линия
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 5),
      math.pi / 2 - 0.3,
      0.6,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

