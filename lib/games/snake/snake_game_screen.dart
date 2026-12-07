// lib/games/snake/snake_game_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../services/firebase_service.dart';
import 'snake_game_logic.dart';
import 'snake_game_settings.dart';
import 'widgets/snake_board_display.dart';

class SnakeGameScreen extends StatefulWidget {
  final SnakeGameSettings settings;

  const SnakeGameScreen({super.key, required this.settings});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  late SnakeGame _game;
  Timer? _timer;
  final FocusNode _focusNode = FocusNode();

  final FirebaseService _firebaseService = FirebaseService();
  late DateTime _startTime;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _startGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        FocusScope.of(context).requestFocus(_focusNode);
      }
    });
  }

  void _startGame() {
    setState(() {
      // Теперь конструктор SnakeGame будет принимать настройки
      _game = SnakeGame(settings: widget.settings);
      _isPaused = false;
      _startTime = DateTime.now();
    });
    _startGameLoop();
  }

  void _startGameLoop() {
    _timer?.cancel();
    // Скорость может быть динамической, например, увеличиваться с набором очков
    final gameSpeed =
    Duration(milliseconds: 200 - (_game.score * 2).clamp(0, 180).toInt());
    _timer = Timer.periodic(gameSpeed, (timer) {
      if (_isPaused || !mounted) return; // Проверка на паузу

      setState(() {
        _game.update();
        if (_game.isGameOver) {
          _timer?.cancel();
          _handleGameOver();
        }
      });
    });
  }

  void _togglePause() {
    if (_game.isGameOver) return;
    setState(() {
      _isPaused = !_isPaused;
    });
    // Если игра возобновлена, запрашиваем фокус для клавиатуры
    if (!_isPaused) {
      FocusScope.of(context).requestFocus(_focusNode);
    }
  }

  Future<void> _handleGameOver() async {
    final score = _game.score;
    final playtime = DateTime.now().difference(_startTime);

    try {
      await _firebaseService.updatePostGameStats(
        finalScore: score,
        playtime: playtime,
        gameType: GameType.snake,
      );
    } catch (e) {
      print("Failed to save Snake stats: $e");
    }

    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.gameOver),
        content: Text(l10n.yourScore(score)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startGame(); // Полный перезапуск игры
            },
            child: Text(l10n.playAgain),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Закрыть диалог
              Navigator.of(context).pop(); // Вернуться на экран выбора режима
            },
            child: Text(l10n.backToMenu),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent || _isPaused) return; // Игнорируем ввод на паузе

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _game.changeDirection(Direction.up);
        break;
      case LogicalKeyboardKey.arrowDown:
        _game.changeDirection(Direction.down);
        break;
      case LogicalKeyboardKey.arrowLeft:
        _game.changeDirection(Direction.left);
        break;
      case LogicalKeyboardKey.arrowRight:
        _game.changeDirection(Direction.right);
        break;
    // Пауза по пробелу
      case LogicalKeyboardKey.space:
        _togglePause();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      autofocus: true,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(l10n.snake),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Center(
              child: Text(
                '${l10n.score.toUpperCase()}: ${_game.score}',
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: _togglePause,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (_isPaused) return;
            if (details.delta.dy > 1) {
              _game.changeDirection(Direction.down);
            } else if (details.delta.dy < -1) {
              _game.changeDirection(Direction.up);
            }
          },
          onHorizontalDragUpdate: (details) {
            if (_isPaused) return;
            if (details.delta.dx > 1) {
              _game.changeDirection(Direction.right);
            } else if (details.delta.dx < -1) {
              _game.changeDirection(Direction.left);
            }
          },
          child: Stack(
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: SnakeGame.cols / SnakeGame.rows,
                  child: SnakeBoardDisplay(
                    game: _game,
                  ),
                ),
              ),
              if (_isPaused)
                Container(
                  color: Colors.black.withOpacity(0.7),
                  child: Center(
                    child: Text(
                      l10n.paused,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}