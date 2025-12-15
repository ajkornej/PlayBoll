import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                      'НАСТРОЙКИ',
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

              // Настройки
              Expanded(
                child: Consumer<SettingsService>(
                  builder: (context, settings, child) {
                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        // Звук
                        _buildSettingCard(
                          icon: settings.soundEnabled
                              ? Icons.volume_up
                              : Icons.volume_off,
                          title: 'Звук',
                          subtitle: settings.soundEnabled ? 'Включён' : 'Выключен',
                          trailing: Switch(
                            value: settings.soundEnabled,
                            onChanged: settings.setSoundEnabled,
                            activeThumbColor: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Вибрация
                        _buildSettingCard(
                          icon: Icons.vibration,
                          title: 'Вибрация',
                          subtitle: settings.vibrationEnabled
                              ? 'Включена'
                              : 'Выключена',
                          trailing: Switch(
                            value: settings.vibrationEnabled,
                            onChanged: settings.setVibrationEnabled,
                            activeThumbColor: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Сложность
                        _buildSettingCard(
                          icon: Icons.speed,
                          title: 'Сложность',
                          subtitle: settings.getDifficultyName(),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildDifficultyButton(
                                context,
                                1,
                                settings.difficulty,
                                'Л',
                                settings,
                              ),
                              const SizedBox(width: 8),
                              _buildDifficultyButton(
                                context,
                                2,
                                settings.difficulty,
                                'С',
                                settings,
                              ),
                              const SizedBox(width: 8),
                              _buildDifficultyButton(
                                context,
                                3,
                                settings.difficulty,
                                'Т',
                                settings,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Секция "О приложении"
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 12),
                          child: Text(
                            'О ПРИЛОЖЕНИИ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),

                        _buildInfoCard(
                          icon: Icons.info_outline,
                          title: 'Версия',
                          value: '1.0.0',
                        ),

                        const SizedBox(height: 12),

                        _buildInfoCard(
                          icon: Icons.sports_basketball,
                          title: 'Play Ball',
                          value: 'Игра с физикой мяча',
                        ),

                        const SizedBox(height: 32),

                        // Сброс прогресса
                        GestureDetector(
                          onTap: () => _showResetDialog(context, settings),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.delete_forever,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Сбросить прогресс',
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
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

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textMuted.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildDifficultyButton(
    BuildContext context,
    int level,
    int currentLevel,
    String label,
    SettingsService settings,
  ) {
    final isSelected = level == currentLevel;
    return GestureDetector(
      onTap: () => settings.setDifficulty(level),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.textMuted,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textMuted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.textMuted,
            size: 24,
          ),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, SettingsService settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Сбросить прогресс?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Все рекорды и разблокированные уровни будут удалены. Это действие нельзя отменить.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Отмена',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              settings.resetProgress();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Прогресс сброшен'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text(
              'Сбросить',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

