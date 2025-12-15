import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/game_service.dart';
import '../models/ball.dart';
import '../models/target.dart';
import '../models/paddle.dart';

class GameCanvas extends StatefulWidget {
  final int level;
  final AnimationController gameLoopController;

  const GameCanvas({
    super.key,
    required this.level,
    required this.gameLoopController,
  });

  @override
  State<GameCanvas> createState() => _GameCanvasState();
}

class _GameCanvasState extends State<GameCanvas> {
  late Ball _ball;
  late List<Target> _targets;
  late Paddle _paddle;
  
  final math.Random _random = math.Random();
  Size _screenSize = Size.zero;
  double _lastTime = 0;
  bool _gameStarted = false;
  
  // Физические константы
  static const double _gravity = 400.0;
  static const double _bounceFactor = 0.95;
  static const double _ballRadius = 20.0;
  static const double _paddleWidth = 120.0;
  static const double _paddleHeight = 20.0;
  static const double _initialBallSpeed = 350.0;

  @override
  void initState() {
    super.initState();
    widget.gameLoopController.addListener(_gameLoop);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.of(context).size;
    if (_screenSize != size) {
      _screenSize = size;
      _initGame();
    }
  }

  void _initGame() {
    _gameStarted = false;
    
    // Платформа внизу экрана
    _paddle = Paddle(
      position: Offset(_screenSize.width / 2, _screenSize.height - 120),
      size: Size(_paddleWidth + widget.level * 5, _paddleHeight),
      color: AppColors.secondary,
    );

    // Мяч на платформе
    _ball = Ball(
      position: Offset(
        _paddle.position.dx,
        _paddle.position.dy - _paddleHeight / 2 - _ballRadius - 5,
      ),
      velocity: Offset.zero,
      radius: _ballRadius,
      color: AppColors.ballColors[widget.level % AppColors.ballColors.length],
    );

    // Генерация целей (блоков)
    _targets = _generateTargets();
  }

  List<Target> _generateTargets() {
    final targets = <Target>[];
    final rows = 3 + (widget.level ~/ 2);
    final cols = 5;
    final blockWidth = (_screenSize.width - 40) / cols;
    final blockHeight = 35.0;
    
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        // Некоторые блоки пропускаем для разнообразия
        if (_random.nextDouble() < 0.15) continue;
        
        final x = 20 + col * blockWidth + blockWidth / 2;
        final y = 120 + row * (blockHeight + 8) + blockHeight / 2;
        
        targets.add(Target(
          position: Offset(x, y),
          radius: blockWidth / 2 - 4, // Используем как полуширину
          points: (10 + row * 5) * widget.level,
          color: AppColors.ballColors[(row + col) % AppColors.ballColors.length],
          size: Size(blockWidth - 8, blockHeight),
        ));
      }
    }
    
    return targets;
  }

  void _launchBall() {
    if (_gameStarted) return;
    
    _gameStarted = true;
    // Запуск мяча под случайным углом вверх
    final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * 0.5;
    final speed = _initialBallSpeed + widget.level * 20;
    
    _ball.velocity = Offset(
      math.cos(angle) * speed,
      math.sin(angle) * speed,
    );
  }

  void _gameLoop() {
    final gameService = context.read<GameService>();
    if (gameService.state != GameState.playing) return;
    if (!_gameStarted) return;

    final currentTime = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final deltaTime = _lastTime == 0 ? 0.016 : (currentTime - _lastTime).clamp(0.0, 0.05);
    _lastTime = currentTime;

    setState(() {
      _updateBall(deltaTime, gameService);
      _checkCollisions(gameService);
      _checkWinCondition(gameService);
    });
  }

  void _updateBall(double dt, GameService gameService) {
    // Небольшая гравитация для интереса
    _ball.velocity = Offset(
      _ball.velocity.dx,
      _ball.velocity.dy + _gravity * dt * 0.3,
    );

    // Ограничение скорости
    final speed = _ball.velocity.distance;
    final maxSpeed = 800.0 + widget.level * 50;
    if (speed > maxSpeed) {
      _ball.velocity = _ball.velocity / speed * maxSpeed;
    }

    // Обновляем позицию
    _ball.position = Offset(
      _ball.position.dx + _ball.velocity.dx * dt,
      _ball.position.dy + _ball.velocity.dy * dt,
    );

    // Отскоки от левой стены
    if (_ball.position.dx - _ball.radius < 0) {
      _ball.position = Offset(_ball.radius, _ball.position.dy);
      _ball.velocity = Offset(-_ball.velocity.dx * _bounceFactor, _ball.velocity.dy);
    }
    
    // Отскоки от правой стены
    if (_ball.position.dx + _ball.radius > _screenSize.width) {
      _ball.position = Offset(_screenSize.width - _ball.radius, _ball.position.dy);
      _ball.velocity = Offset(-_ball.velocity.dx * _bounceFactor, _ball.velocity.dy);
    }

    // Отскок от потолка
    if (_ball.position.dy - _ball.radius < 80) {
      _ball.position = Offset(_ball.position.dx, 80 + _ball.radius);
      _ball.velocity = Offset(_ball.velocity.dx, -_ball.velocity.dy * _bounceFactor);
    }

    // Проверка столкновения с платформой
    _checkPaddleCollision();

    // Проверка падения мяча — сразу проигрыш!
    if (_ball.position.dy + _ball.radius > _screenSize.height - 40) {
      debugPrint('💀 Ball missed! Game Over!');
      gameService.gameOver();
    }
  }

  void _checkPaddleCollision() {
    final ballRect = Rect.fromCircle(center: _ball.position, radius: _ball.radius);
    final paddleRect = _paddle.rect;

    if (ballRect.overlaps(paddleRect) && _ball.velocity.dy > 0) {
      // Отскок от платформы
      _ball.position = Offset(
        _ball.position.dx,
        paddleRect.top - _ball.radius,
      );

      // Угол отскока зависит от места попадания на платформу
      final hitPos = (_ball.position.dx - _paddle.position.dx) / (_paddle.size.width / 2);
      final angle = -math.pi / 2 + hitPos * math.pi / 3; // от -120° до -60°
      
      // Увеличиваем скорость на 5% при каждом отскоке от платформы!
      final speed = _ball.velocity.distance * 1.05;
      final minSpeed = _initialBallSpeed * 0.8;
      final maxSpeed = 1200.0; // Максимальная скорость
      final actualSpeed = speed.clamp(minSpeed, maxSpeed);
      
      _ball.velocity = Offset(
        math.cos(angle) * actualSpeed,
        math.sin(angle) * actualSpeed,
      );
      
      debugPrint('🏓 Paddle hit! Speed: ${actualSpeed.toStringAsFixed(0)}');
    }
  }

  void _resetBall() {
    _gameStarted = false;
    _ball.position = Offset(
      _paddle.position.dx,
      _paddle.position.dy - _paddleHeight / 2 - _ball.radius - 5,
    );
    _ball.velocity = Offset.zero;
  }

  void _checkCollisions(GameService gameService) {
    final targetsToRemove = <Target>[];
    
    for (final target in _targets) {
      final targetRect = Rect.fromCenter(
        center: target.position,
        width: target.size?.width ?? target.radius * 2,
        height: target.size?.height ?? target.radius * 2,
      );
      
      final ballRect = Rect.fromCircle(center: _ball.position, radius: _ball.radius);
      
      if (ballRect.overlaps(targetRect)) {
        targetsToRemove.add(target);
        gameService.addScore(target.points);
        
        // Определяем сторону столкновения для отскока
        final overlapLeft = ballRect.right - targetRect.left;
        final overlapRight = targetRect.right - ballRect.left;
        final overlapTop = ballRect.bottom - targetRect.top;
        final overlapBottom = targetRect.bottom - ballRect.top;
        
        final minOverlapX = math.min(overlapLeft, overlapRight);
        final minOverlapY = math.min(overlapTop, overlapBottom);
        
        if (minOverlapX < minOverlapY) {
          _ball.velocity = Offset(-_ball.velocity.dx, _ball.velocity.dy);
        } else {
          _ball.velocity = Offset(_ball.velocity.dx, -_ball.velocity.dy);
        }
        
        break; // Один отскок за кадр
      }
    }
    
    _targets.removeWhere((t) => targetsToRemove.contains(t));
  }

  void _checkWinCondition(GameService gameService) {
    if (_targets.isEmpty) {
      gameService.levelComplete();
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      // Двигаем платформу
      final newX = (_paddle.position.dx + details.delta.dx)
          .clamp(_paddle.size.width / 2, _screenSize.width - _paddle.size.width / 2);
      _paddle.position = Offset(newX, _paddle.position.dy);
      
      // Если мяч ещё не запущен, двигаем его вместе с платформой
      if (!_gameStarted) {
        _ball.position = Offset(
          newX,
          _paddle.position.dy - _paddleHeight / 2 - _ball.radius - 5,
        );
      }
    });
  }

  void _onTapUp(TapUpDetails details) {
    if (!_gameStarted) {
      _launchBall();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onTapUp: _onTapUp,
      child: CustomPaint(
        size: Size.infinite,
        painter: GamePainter(
          ball: _ball,
          targets: _targets,
          paddle: _paddle,
          gameStarted: _gameStarted,
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.gameLoopController.removeListener(_gameLoop);
    super.dispose();
  }
}

class GamePainter extends CustomPainter {
  final Ball ball;
  final List<Target> targets;
  final Paddle paddle;
  final bool gameStarted;

  GamePainter({
    required this.ball,
    required this.targets,
    required this.paddle,
    required this.gameStarted,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Рисуем блоки (цели)
    for (final target in targets) {
      _drawBlock(canvas, target);
    }

    // Рисуем платформу
    _drawPaddle(canvas, paddle);

    // Рисуем мяч
    _drawBall(canvas, ball);

    // Подсказка если мяч не запущен
    if (!gameStarted) {
      _drawHint(canvas, size);
    }
  }

  void _drawBall(Canvas canvas, Ball ball) {
    // Тень
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(
      ball.position + const Offset(2, 4),
      ball.radius,
      shadowPaint,
    );

    // Основной цвет мяча с градиентом
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.3),
      colors: [
        Colors.white.withValues(alpha: 0.8),
        ball.color,
        ball.color.withValues(alpha: 0.7),
      ],
      stops: const [0.0, 0.3, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: ball.position, radius: ball.radius),
      );

    canvas.drawCircle(ball.position, ball.radius, paint);

    // Блик
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6);
    canvas.drawCircle(
      ball.position + Offset(-ball.radius * 0.3, -ball.radius * 0.3),
      ball.radius * 0.25,
      highlightPaint,
    );
  }

  void _drawBlock(Canvas canvas, Target target) {
    final rect = Rect.fromCenter(
      center: target.position,
      width: target.size?.width ?? target.radius * 2,
      height: target.size?.height ?? 30,
    );

    // Тень
    final shadowRect = rect.shift(const Offset(2, 3));
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, const Radius.circular(6)),
      shadowPaint,
    );

    // Градиент блока
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        target.color.withValues(alpha: 1.0),
        target.color.withValues(alpha: 0.7),
      ],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect);

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(rrect, paint);

    // Обводка
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect, strokePaint);

    // Блик сверху
    final highlightRect = Rect.fromLTWH(
      rect.left + 4,
      rect.top + 2,
      rect.width - 8,
      4,
    );
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(highlightRect, const Radius.circular(2)),
      highlightPaint,
    );
  }

  void _drawPaddle(Canvas canvas, Paddle paddle) {
    final rect = paddle.rect;

    // Тень
    final shadowRect = rect.shift(const Offset(0, 4));
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, const Radius.circular(10)),
      shadowPaint,
    );

    // Градиент платформы
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        paddle.color.withValues(alpha: 1.0),
        paddle.color.withValues(alpha: 0.6),
      ],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect);

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rrect, paint);

    // Обводка
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rrect, strokePaint);

    // Блик
    final highlightRect = Rect.fromLTWH(
      rect.left + 8,
      rect.top + 3,
      rect.width - 16,
      4,
    );
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(highlightRect, const Radius.circular(2)),
      highlightPaint,
    );
  }

  void _drawHint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Нажми чтобы начать',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        size.height / 2 + 50,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}
