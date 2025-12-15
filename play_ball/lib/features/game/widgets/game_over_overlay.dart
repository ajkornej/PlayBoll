import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class GameOverOverlay extends StatefulWidget {
  final int score;
  final bool isVictory;
  final VoidCallback? onNextLevel;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const GameOverOverlay({
    super.key,
    required this.score,
    required this.isVictory,
    this.onNextLevel,
    required this.onRestart,
    required this.onExit,
  });

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.isVictory
                    ? [AppColors.success.withValues(alpha: 0.3), AppColors.surface]
                    : [AppColors.error.withValues(alpha: 0.3), AppColors.surface],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (widget.isVictory ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.4),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Иконка результата
                Icon(
                  widget.isVictory
                      ? Icons.emoji_events
                      : Icons.sentiment_dissatisfied,
                  color: widget.isVictory ? AppColors.accent : AppColors.error,
                  size: 80,
                ),
                const SizedBox(height: 16),
                
                // Заголовок
                Text(
                  widget.isVictory ? 'ПОБЕДА!' : 'ИГРА ОКОНЧЕНА',
                  style: TextStyle(
                    color: widget.isVictory ? AppColors.accent : AppColors.error,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Очки
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'ОЧКИ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.score}',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Кнопки
                if (widget.isVictory && widget.onNextLevel != null)
                  _buildButton(
                    icon: Icons.arrow_forward,
                    label: 'ДАЛЬШЕ',
                    color: AppColors.success,
                    onTap: widget.onNextLevel!,
                  ),
                if (widget.isVictory && widget.onNextLevel != null)
                  const SizedBox(height: 12),
                
                _buildButton(
                  icon: Icons.refresh,
                  label: 'ЗАНОВО',
                  color: AppColors.secondary,
                  onTap: widget.onRestart,
                ),
                const SizedBox(height: 12),
                _buildButton(
                  icon: Icons.home,
                  label: 'МЕНЮ',
                  color: AppColors.textMuted,
                  onTap: widget.onExit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

