// lib/games/snake/snake_multi_chaos_game_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import 'snake_multi_chaos_game_logic.dart';
import 'snake_multi_chaos_game_settings.dart';
import 'widgets/snake_board_display.dart';

class SnakeMultiChaosGameScreen extends StatefulWidget {
  final SnakeMultiChaosGameSettings settings;

  const SnakeMultiChaosGameScreen({super.key, required this.settings});

  @override
  State<SnakeMultiChaosGameScreen> createState() => _SnakeMultiChaosGameScreenState();
}

class _SnakeMultiChaosGameScreenState extends State<SnakeMultiChaosGameScreen> {
  late MultiSnakeChaosGame _game;
  Timer? _timer;
  final FocusNode _focusNode = FocusNode();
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
      _game = MultiSnakeChaosGame(settings: widget.settings);
      _isPaused = false;
    });
    _startGameLoop();
  }

  void _startGameLoop() {
    _timer?.cancel();
    // Скорость игры, можно сделать зависимой от количества змеек или их длины
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isPaused || !mounted) return;

      setState(() {
        _game.updateBotDirections(); // Обновляем направления ботов
        _game.update(); // Обновляем состояние игры
        if (_game.isGameOver()) {
          _timer?.cancel();
          _handleGameOver();
        }
      });
    });
  }

  void _togglePause() {
    if (_game.isGameOver()) return;
    setState(() {
      _isPaused = !_isPaused;
    });
    if (!_isPaused) {
      FocusScope.of(context).requestFocus(_focusNode);
    }
  }

  void _handleGameOver() {
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    String title;
    String content;

    final remainingSnakes = _game.snakes.where((s) => s.isAlive).toList();
    if (remainingSnakes.isEmpty) {
      title = l10n.gameOver;
      content = "Все змейки погибли!"; // TODO: Localize
    } else {
      final winnerSnake = remainingSnakes.first;
      if (winnerSnake.id == 'player') {
        title = l10n.victory;
        content = "Вы победили! Ваша длина: ${winnerSnake.score}"; // TODO: Localize
      } else {
        title = l10n.gameOver;
        content = "${winnerSnake.id} победил! Его длина: ${winnerSnake.score}"; // TODO: Localize
      }
    }


    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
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
    if (event is! KeyDownEvent || _isPaused) return;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _game.changePlayerSnakeDirection(Direction.up);
        break;
      case LogicalKeyboardKey.arrowDown:
        _game.changePlayerSnakeDirection(Direction.down);
        break;
      case LogicalKeyboardKey.arrowLeft:
        _game.changePlayerSnakeDirection(Direction.left);
        break;
      case LogicalKeyboardKey.arrowRight:
        _game.changePlayerSnakeDirection(Direction.right);
        break;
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
          title: Text(l10n.multiSnakeChaos),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: _togglePause,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            _buildScorePanel(l10n),
            Expanded(
              child: GestureDetector(
                onVerticalDragUpdate: (details) {
                  if (_isPaused) return;
                  if (details.delta.dy > 1) {
                    _game.changePlayerSnakeDirection(Direction.down);
                  } else if (details.delta.dy < -1) {
                    _game.changePlayerSnakeDirection(Direction.up);
                  }
                },
                onHorizontalDragUpdate: (details) {
                  if (_isPaused) return;
                  if (details.delta.dx > 1) {
                    _game.changePlayerSnakeDirection(Direction.right);
                  } else if (details.delta.dx < -1) {
                    _game.changePlayerSnakeDirection(Direction.left);
                  }
                },
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0, // Квадратное поле
                    child: SnakeBoardDisplay(
                      game: _game,
                    ),
                  ),
                ),
              ),
            ),
            if (_isPaused)
              Container(
                color: Colors.black.withOpacity(0.7),
                alignment: Alignment.center,
                child: Text(
                  l10n.paused,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScorePanel(AppLocalizations l10n) {
    // Отображаем счет игрока и количество живых змеек
    final playerSnake = _game.playerSnake;
    final aliveSnakesCount = _game.snakes.where((s) => s.isAlive).length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            '${l10n.you}: ${playerSnake?.score ?? 0}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
            ),
          ),
          Text(
            'Живых змеек: $aliveSnakesCount', // TODO: Localize
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}