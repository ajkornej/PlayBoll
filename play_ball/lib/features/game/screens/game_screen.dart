import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/game_service.dart';
import '../../../core/services/settings_service.dart';
import '../widgets/game_canvas.dart';
import '../widgets/game_hud.dart';
import '../widgets/pause_overlay.dart';
import '../widgets/game_over_overlay.dart';

class GameScreen extends StatefulWidget {
  final int level;

  const GameScreen({
    super.key,
    required this.level,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late AnimationController _gameLoopController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _gameLoopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGame();
    });
  }

  void _startGame() {
    final gameService = context.read<GameService>();
    gameService.startGame(widget.level);
    setState(() => _isInitialized = true);
  }

  @override
  void dispose() {
    _gameLoopController.dispose();
    super.dispose();
  }

  void _onPause() {
    context.read<GameService>().pauseGame();
  }

  void _onResume() {
    context.read<GameService>().resumeGame();
  }

  void _onRestart() {
    final gameService = context.read<GameService>();
    gameService.startGame(widget.level);
  }

  void _onNextLevel() {
    final gameService = context.read<GameService>();
    final settingsService = context.read<SettingsService>();
    
    // Сохраняем рекорд
    settingsService.saveHighScore(widget.level, gameService.score);
    
    // Разблокируем следующий уровень
    if (widget.level < 10) {
      settingsService.unlockLevel(widget.level + 1);
      Navigator.pushReplacementNamed(
        context,
        '/game',
        arguments: {'level': widget.level + 1},
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _onExit() {
    final gameService = context.read<GameService>();
    final settingsService = context.read<SettingsService>();
    
    // Сохраняем рекорд при выходе
    if (gameService.score > 0) {
      settingsService.saveHighScore(widget.level, gameService.score);
    }
    
    gameService.resetGame();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _onPause();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.gameGradient,
          ),
          child: SafeArea(
            child: Consumer<GameService>(
              builder: (context, gameService, child) {
                return Stack(
                  children: [
                    // Игровое поле
                    if (_isInitialized)
                      GameCanvas(
                        level: widget.level,
                        gameLoopController: _gameLoopController,
                      ),

                    // HUD (очки, жизни, пауза)
                    GameHUD(
                      level: widget.level,
                      score: gameService.score,
                      lives: gameService.lives,
                      targetScore: gameService.getTargetScore(),
                      onPause: _onPause,
                    ),

                    // Оверлей паузы
                    if (gameService.state == GameState.paused)
                      PauseOverlay(
                        onResume: _onResume,
                        onRestart: _onRestart,
                        onExit: _onExit,
                      ),

                    // Оверлей окончания игры
                    if (gameService.state == GameState.gameOver)
                      GameOverOverlay(
                        score: gameService.score,
                        isVictory: false,
                        onRestart: _onRestart,
                        onExit: _onExit,
                      ),

                    // Оверлей победы
                    if (gameService.state == GameState.levelComplete)
                      GameOverOverlay(
                        score: gameService.score,
                        isVictory: true,
                        onNextLevel: _onNextLevel,
                        onRestart: _onRestart,
                        onExit: _onExit,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

