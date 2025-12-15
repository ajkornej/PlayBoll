import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Основные цвета
  static const Color primary = Color(0xFFFF6B35);      // Оранжевый
  static const Color secondary = Color(0xFF4ECDC4);    // Бирюзовый
  static const Color accent = Color(0xFFFFE66D);       // Жёлтый
  
  // Фоновые цвета
  static const Color background = Color(0xFF1A1A2E);   // Тёмно-синий
  static const Color surface = Color(0xFF16213E);      // Синий поверхности
  static const Color surfaceLight = Color(0xFF0F3460); // Светлый синий
  
  // Текстовые цвета
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8B8D1);
  static const Color textMuted = Color(0xFF6C6C8A);
  
  // Игровые цвета
  static const Color ballOrange = Color(0xFFFF6B35);
  static const Color ballBlue = Color(0xFF4ECDC4);
  static const Color ballYellow = Color(0xFFFFE66D);
  static const Color ballPink = Color(0xFFFF6B9D);
  static const Color ballGreen = Color(0xFF95E1A3);
  
  // Градиенты
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFFFF8E53)],
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, Color(0xFF0F0F1A)],
  );
  
  static const LinearGradient gameGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
  );
  
  // Статусные цвета
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB800);
  static const Color error = Color(0xFFE53935);
  
  // Список цветов мячей для разных уровней
  static const List<Color> ballColors = [
    ballOrange,
    ballBlue,
    ballYellow,
    ballPink,
    ballGreen,
  ];
}

