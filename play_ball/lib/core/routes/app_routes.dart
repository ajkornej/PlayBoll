import 'package:flutter/material.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/game/screens/game_screen.dart';
import '../../features/levels/screens/levels_screen.dart';
import '../../features/records/screens/records_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String game = '/game';
  static const String levels = '/levels';
  static const String records = '/records';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _buildPageRoute(const HomeScreen(), settings);
      
      case game:
        final args = settings.arguments as Map<String, dynamic>?;
        final level = args?['level'] as int? ?? 1;
        return _buildPageRoute(GameScreen(level: level), settings);
      
      case levels:
        return _buildPageRoute(const LevelsScreen(), settings);
      
      case records:
        return _buildPageRoute(const RecordsScreen(), settings);
      
      case AppRoutes.settings:
        return _buildPageRoute(const SettingsScreen(), settings);
      
      default:
        return _buildPageRoute(const HomeScreen(), settings);
    }
  }

  static PageRouteBuilder _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        
        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );
        
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

