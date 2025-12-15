import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static const String _soundKey = 'sound_enabled';
  static const String _vibrationKey = 'vibration_enabled';
  static const String _difficultyKey = 'difficulty';
  static const String _highScoresKey = 'high_scores';
  static const String _unlockedLevelsKey = 'unlocked_levels';

  SharedPreferences? _prefs;
  
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  int _difficulty = 1; // 1 - easy, 2 - medium, 3 - hard
  int _unlockedLevels = 1;
  Map<int, int> _highScores = {};

  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  int get difficulty => _difficulty;
  int get unlockedLevels => _unlockedLevels;
  Map<int, int> get highScores => Map.unmodifiable(_highScores);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadSettings();
  }

  void _loadSettings() {
    _soundEnabled = _prefs?.getBool(_soundKey) ?? true;
    _vibrationEnabled = _prefs?.getBool(_vibrationKey) ?? true;
    _difficulty = _prefs?.getInt(_difficultyKey) ?? 1;
    _unlockedLevels = _prefs?.getInt(_unlockedLevelsKey) ?? 1;
    
    // Загружаем рекорды
    final scoresString = _prefs?.getString(_highScoresKey) ?? '';
    if (scoresString.isNotEmpty) {
      _highScores = _parseHighScores(scoresString);
    }
    
    notifyListeners();
  }

  Map<int, int> _parseHighScores(String data) {
    final scores = <int, int>{};
    try {
      final pairs = data.split(',');
      for (final pair in pairs) {
        final parts = pair.split(':');
        if (parts.length == 2) {
          scores[int.parse(parts[0])] = int.parse(parts[1]);
        }
      }
    } catch (e) {
      debugPrint('Error parsing high scores: $e');
    }
    return scores;
  }

  String _serializeHighScores(Map<int, int> scores) {
    return scores.entries.map((e) => '${e.key}:${e.value}').join(',');
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    await _prefs?.setBool(_soundKey, value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    await _prefs?.setBool(_vibrationKey, value);
    notifyListeners();
  }

  Future<void> setDifficulty(int value) async {
    _difficulty = value.clamp(1, 3);
    await _prefs?.setInt(_difficultyKey, _difficulty);
    notifyListeners();
  }

  Future<void> unlockLevel(int level) async {
    if (level > _unlockedLevels) {
      _unlockedLevels = level;
      await _prefs?.setInt(_unlockedLevelsKey, level);
      notifyListeners();
    }
  }

  Future<void> saveHighScore(int level, int score) async {
    final currentBest = _highScores[level] ?? 0;
    if (score > currentBest) {
      _highScores[level] = score;
      await _prefs?.setString(_highScoresKey, _serializeHighScores(_highScores));
      notifyListeners();
    }
  }

  int getHighScore(int level) {
    return _highScores[level] ?? 0;
  }

  int getTotalScore() {
    return _highScores.values.fold(0, (sum, score) => sum + score);
  }

  String getDifficultyName() {
    switch (_difficulty) {
      case 1:
        return 'Легко';
      case 2:
        return 'Средне';
      case 3:
        return 'Сложно';
      default:
        return 'Легко';
    }
  }

  Future<void> resetProgress() async {
    _highScores.clear();
    _unlockedLevels = 1;
    await _prefs?.remove(_highScoresKey);
    await _prefs?.setInt(_unlockedLevelsKey, 1);
    notifyListeners();
  }
}

