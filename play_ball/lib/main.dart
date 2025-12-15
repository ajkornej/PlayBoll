import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/services/game_service.dart';
import 'core/services/settings_service.dart';
import 'core/services/audio_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Блокируем ориентацию для лучшего игрового опыта
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Инициализируем сервисы
  final settingsService = SettingsService();
  await settingsService.init();
  
  final audioService = AudioService();
  final gameService = GameService();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsService),
        ChangeNotifierProvider.value(value: audioService),
        ChangeNotifierProvider.value(value: gameService),
      ],
      child: const PlayBallApp(),
    ),
  );
}
