import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TitleText extends StatelessWidget {
  final String title;
  final String subtitle;

  const TitleText({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.accent, AppColors.secondary],
          ).createShader(bounds),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 4,
              shadows: [
                Shadow(
                  color: AppColors.primary,
                  blurRadius: 20,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 18,
            color: AppColors.textSecondary.withValues(alpha: 0.8),
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

