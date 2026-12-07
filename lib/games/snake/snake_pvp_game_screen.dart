import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../services/firebase_service.dart';
import 'snake_bot_player.dart';
import 'snake_pvp_game_logic.dart';
import '../../common/enums.dart';
import 'snake_game_settings.dart'; // ADDED

class SnakePvpGameScreen extends StatefulWidget {
  final SnakeGameSettings settings; // ADDED

  const SnakePvpGameScreen({super.key, required this.settings}); // MODIFIED

  @override
  State<SnakePvpGameScreen> createState() => _SnakePvpGameScreenState();
}

class _SnakePvpGameScreenState extends State<SnakePvpGameScreen> {
  late SnakePvpGame _game;
  late SnakeBotPlayer _bot;
  Timer? _timer;
  final FocusNode _focusNode = FocusNode();
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _game = SnakePvpGame(settings: widget.settings); // MODIFIED
    _bot = SnakeBotPlayer();
    _startGameLoop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        FocusScope.of(context).requestFocus(_focusNode);
      }
    });
  }

  void _startGameLoop() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (_game.isGameOver) {
        _timer?.cancel();
        _handleGameOver();
        return;
      }

      _bot.makeMove(_game);

      setState(() {
        _game.update();
      });
    });
  }

  void _restartGame() {
    setState(() {
      _game.startGame();
    });
    _startGameLoop();
  }

  Future<void> _handleGameOver() async {
    await _firebaseService.updatePvpResult(
      totalScore: _game.humanScore,
      victory: _game.winner == PlayerType.human,
      gameType: GameType.snake,
    );

    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    String title;
    String content = "${l10n.you}: ${_game.humanScore} - ${l10n.bot}: ${_game.botScore}";

    if (_game.winner == PlayerType.human) {
      title = l10n.victory;
    } else if (_game.winner == PlayerType.bot) {
      title = l10n.gameOver;
    } else {
      title = l10n.draw;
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
              _restartGame();
            },
            child: Text(l10n.playAgain),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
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
    if (event is! KeyDownEvent) return;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _game.changeHumanDirection(Direction.up);
        break;
      case LogicalKeyboardKey.arrowDown:
        _game.changeHumanDirection(Direction.down);
        break;
      case LogicalKeyboardKey.arrowLeft:
        _game.changeHumanDirection(Direction.left);
        break;
      case LogicalKeyboardKey.arrowRight:
        _game.changeHumanDirection(Direction.right);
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
          title: Text('${l10n.snake} - ${l10n.pvpVsBot}'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Column(
          children: [
            _buildScorePanel(l10n),
            Expanded(
              child: GestureDetector(
                onVerticalDragUpdate: (details) {
                  if (details.delta.dy > 1) {
                    _game.changeHumanDirection(Direction.down);
                  } else if (details.delta.dy < -1) {
                    _game.changeHumanDirection(Direction.up);
                  }
                },
                onHorizontalDragUpdate: (details) {
                  if (details.delta.dx > 1) {
                    _game.changeHumanDirection(Direction.right);
                  } else if (details.delta.dx < -1) {
                    _game.changeHumanDirection(Direction.left);
                  }
                },
                child: Center(
                  child: AspectRatio(
                    aspectRatio: SnakePvpGame.cols / SnakePvpGame.rows,
                    child: Container(
                      decoration: BoxDecoration(
                        border:
                        Border.all(color: Colors.grey.shade800, width: 2),
                      ),
                      child: _buildGameBoard(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScorePanel(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            '${l10n.you}: ${_game.humanScore}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.greenAccent,
            ),
          ),
          Text(
            '${l10n.bot}: ${_game.botScore}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameBoard() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: SnakePvpGame.cols,
      ),
      itemCount: SnakePvpGame.rows * SnakePvpGame.cols,
      itemBuilder: (context, index) {
        final col = index % SnakePvpGame.cols;
        final row = index ~/ SnakePvpGame.cols;
        final currentPoint = Point(col, row);

        Color color = Colors.grey.shade900;

        if (_game.humanSnake.contains(currentPoint)) {
          color = currentPoint == _game.humanSnake.first
              ? Colors.lightGreenAccent
              : Colors.green;
        } else if (_game.botSnake.contains(currentPoint)) {
          color = currentPoint == _game.botSnake.first
              ? Colors.lightBlueAccent
              : Colors.blue.shade700;
        } else if (currentPoint == _game.humanFood) {
          color = Colors.red;
        } else if (currentPoint == _game.botFood) {
          color = Colors.yellow;
        }

        return Container(
          margin: const EdgeInsets.all(0.5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      },
    );
  }
}