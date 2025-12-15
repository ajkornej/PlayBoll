import 'package:flutter/foundation.dart';

class AudioService extends ChangeNotifier {
  bool _isMuted = false;

  bool get isMuted => _isMuted;

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  void setMuted(bool value) {
    _isMuted = value;
    notifyListeners();
  }

  Future<void> playBounce() async {
    if (_isMuted) return;
    // Звук отскока мяча
    debugPrint('🔊 Playing bounce sound');
  }

  Future<void> playScore() async {
    if (_isMuted) return;
    // Звук набора очков
    debugPrint('🔊 Playing score sound');
  }

  Future<void> playGameOver() async {
    if (_isMuted) return;
    // Звук окончания игры
    debugPrint('🔊 Playing game over sound');
  }

  Future<void> playLevelComplete() async {
    if (_isMuted) return;
    // Звук завершения уровня
    debugPrint('🔊 Playing level complete sound');
  }

  Future<void> playButtonTap() async {
    if (_isMuted) return;
    // Звук нажатия кнопки
    debugPrint('🔊 Playing button tap sound');
  }
}

