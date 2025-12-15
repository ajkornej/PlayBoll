import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class LevelCard extends StatefulWidget {
  final int level;
  final bool isUnlocked;
  final int highScore;
  final int stars;
  final VoidCallback? onTap;

  const LevelCard({
    super.key,
    required this.level,
    required this.isUnlocked,
    required this.highScore,
    required this.stars,
    this.onTap,
  });

  @override
  State<LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<LevelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 300 + widget.level * 50),
      vsync: this,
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
    final color = widget.isUnlocked
        ? AppColors.ballColors[(widget.level - 1) % AppColors.ballColors.length]
        : AppColors.textMuted;

    return ScaleTransition(
      scale: CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
      child: GestureDetector(
        onTapDown: widget.isUnlocked ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: widget.isUnlocked
            ? (_) {
                setState(() => _isPressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: () => setState(() => _isPressed = false),
        child: Transform.scale(
          scale: _isPressed ? 0.95 : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
            gradient: widget.isUnlocked
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.3),
                      AppColors.surface,
                    ],
                  )
                : null,
            color: widget.isUnlocked ? null : AppColors.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isUnlocked ? color : AppColors.textMuted.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: widget.isUnlocked
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // Номер уровня
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${widget.level}',
                      style: TextStyle(
                        color: widget.isUnlocked ? color : AppColors.textMuted,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.isUnlocked && widget.highScore > 0)
                      Text(
                        '${widget.highScore}',
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),

              // Замок для заблокированных уровней
              if (!widget.isUnlocked)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock,
                      color: AppColors.textMuted,
                      size: 32,
                    ),
                  ),
                ),

              // Звёзды
              if (widget.isUnlocked)
                Positioned(
                  bottom: 8,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final hasstar = index < widget.stars;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          hasstar ? Icons.star : Icons.star_border,
                          color: hasstar ? AppColors.accent : AppColors.textMuted,
                          size: 20,
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

