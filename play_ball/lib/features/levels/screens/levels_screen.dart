import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/settings_service.dart';
import '../widgets/level_card.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  static const int totalLevels = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Заголовок
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'УРОВНИ',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),

              // Сетка уровней
              Expanded(
                child: Consumer<SettingsService>(
                  builder: (context, settings, child) {
                    return GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: totalLevels,
                      itemBuilder: (context, index) {
                        final level = index + 1;
                        final isUnlocked = level <= settings.unlockedLevels;
                        final highScore = settings.getHighScore(level);

                        return LevelCard(
                          level: level,
                          isUnlocked: isUnlocked,
                          highScore: highScore,
                          stars: _calculateStars(level, highScore),
                          onTap: isUnlocked
                              ? () => Navigator.pushNamed(
                                    context,
                                    '/game',
                                    arguments: {'level': level},
                                  )
                              : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateStars(int level, int highScore) {
    if (highScore == 0) return 0;
    final targetScore = level * 100;
    if (highScore >= targetScore * 1.5) return 3;
    if (highScore >= targetScore) return 2;
    if (highScore >= targetScore * 0.5) return 1;
    return 0;
  }
}

