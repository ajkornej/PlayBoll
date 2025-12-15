import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../widgets/menu_button.dart';
import '../widgets/animated_ball.dart';
import '../widgets/title_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    
    _fadeController.forward();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                const SizedBox(height: 40),
                
                // Анимированный мячик
                AnimatedBall(controller: _bounceController),
                
                const SizedBox(height: 20),
                
                // Заголовок
                const TitleText(
                  title: 'PLAY BALL',
                  subtitle: 'Поймай ритм!',
                ),
                
                const SizedBox(height: 60),
                
                // Кнопки меню
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MenuButton(
                          icon: Icons.play_arrow_rounded,
                          label: 'ИГРАТЬ',
                          color: AppColors.primary,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.game,
                            arguments: {'level': 1},
                          ),
                          delay: 0,
                        ),
                        const SizedBox(height: 16),
                        MenuButton(
                          icon: Icons.layers_rounded,
                          label: 'УРОВНИ',
                          color: AppColors.secondary,
                          onTap: () => Navigator.pushNamed(context, AppRoutes.levels),
                          delay: 100,
                        ),
                        const SizedBox(height: 16),
                        MenuButton(
                          icon: Icons.emoji_events_rounded,
                          label: 'РЕКОРДЫ',
                          color: AppColors.accent,
                          onTap: () => Navigator.pushNamed(context, AppRoutes.records),
                          delay: 200,
                        ),
                        const SizedBox(height: 16),
                        MenuButton(
                          icon: Icons.settings_rounded,
                          label: 'НАСТРОЙКИ',
                          color: AppColors.surfaceLight,
                          onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                          delay: 300,
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Версия
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    'v1.0.0',
                    style: TextStyle(
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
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

