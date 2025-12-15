import 'package:flutter/foundation.dart';

enum GameState { idle, playing, paused, gameOver, levelComplete }

class GameService extends ChangeNotifier {
  GameState _state = GameState.idle;
  int _score = 0;
  int _currentLevel = 1;
  int _lives = 3;
  int _combo = 0;

  GameState get state => _state;
  int get score => _score;
  int get currentLevel => _currentLevel;
  int get lives => _lives;
  int get combo => _combo;
  bool get isPlaying => _state == GameState.playing;

  void startGame(int level) {
    _currentLevel = level;
    _score = 0;
    _lives = 3;
    _combo = 0;
    _state = GameState.playing;
    debugPrint('🎮 Game started: Level $level');
    notifyListeners();
  }

  void pauseGame() {
    if (_state == GameState.playing) {
      _state = GameState.paused;
      debugPrint('⏸️ Game paused');
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_state == GameState.paused) {
      _state = GameState.playing;
      debugPrint('▶️ Game resumed');
      notifyListeners();
    }
  }

  void addScore(int points) {
    _combo++;
    final bonusMultiplier = 1 + (_combo ~/ 5) * 0.5;
    final totalPoints = (points * bonusMultiplier).round();
    _score += totalPoints;
    debugPrint('⭐ Score: +$totalPoints (combo: $_combo)');
    notifyListeners();
  }

  void resetCombo() {
    _combo = 0;
    notifyListeners();
  }

  void loseLife() {
    _lives--;
    _combo = 0;
    debugPrint('💔 Lives: $_lives');
    
    if (_lives <= 0) {
      gameOver();
    } else {
      notifyListeners();
    }
  }

  void gameOver() {
    _state = GameState.gameOver;
    debugPrint('💀 Game Over! Final score: $_score');
    notifyListeners();
  }

  void levelComplete() {
    _state = GameState.levelComplete;
    debugPrint('🎉 Level $_currentLevel Complete! Score: $_score');
    notifyListeners();
  }

  void resetGame() {
    _state = GameState.idle;
    _score = 0;
    _lives = 3;
    _combo = 0;
    notifyListeners();
  }

  // Настройки сложности уровней
  double getGravity() {
    return 9.8 + (_currentLevel * 0.5);
  }

  double getBallSpeed() {
    return 1.0 + (_currentLevel * 0.1);
  }

  int getTargetScore() {
    return _currentLevel * 100;
  }

  double getObstacleSpeed() {
    return 2.0 + (_currentLevel * 0.3);
  }
}

