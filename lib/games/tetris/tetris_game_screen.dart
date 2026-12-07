import 'dart:async';

import 'package:flutter/material.dart';

import '../../common/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../services/firebase_service.dart';
import '../../widgets/game_controls.dart';
import 'common/tetris_game_mixin.dart';
import 'game_logic/board.dart';
import 'tetris_game_settings.dart'; // ADDED
import 'widgets/game_board_display.dart';
import 'widgets/game_info_panel.dart';

class TetrisGameScreen extends StatefulWidget {
  final TetrisGameSettings settings; // ADDED

  const TetrisGameScreen({super.key, required this.settings}); // MODIFIED

  @override
  State<TetrisGameScreen> createState() => _TetrisGameScreenState();
}

class _TetrisGameScreenState extends State<TetrisGameScreen>
    with TetrisGameMixin {
  @override
  @protected
  GameBoard get game => _game;
  late GameBoard _game;

  @override
  @protected
  FocusNode get focusNode => _focusNode;
  final FocusNode _focusNode = FocusNode();

  @override
  @protected
  bool get isGameOver => _isGameOver;
  bool _isGameOver = false;

  @override
  @protected
  bool get isPaused => _isPaused;
  bool _isPaused = false;

  @override
  @protected
  set isPaused(bool value) => setState(() => _isPaused = value);

  @override
  @protected
  Timer? timer;

  late DateTime _startTime;
  final FirebaseService _firebaseService = FirebaseService();

  Duration get gameSpeed => Duration(milliseconds: 500 - (_game.level * 20));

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

  @override
  void dispose() {
    timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _game = GameBoard(settings: widget.settings); // MODIFIED
      _isGameOver = false;
      _isPaused = false;
      _startTime = DateTime.now();
    });
    restartTimer();
  }

  @override
  @protected
  void restartTimer() {
    timer?.cancel();
    timer = Timer.periodic(gameSpeed, (t) {
      if (!isPaused && mounted) {
        performMove(() => _game.moveDown());
      }
    });
  }

  @override
  @protected
  void performMove(VoidCallback moveFunction) {
    if (isGameOver || isPaused) return;
    setState(() {
      moveFunction();
      if (_game.isGameOver()) {
        _handleGameOver();
      }
    });
  }

  Future<void> _handleGameOver() async {
    timer?.cancel();
    setState(() => _isGameOver = true);
    final score = _game.score;
    final playtime = DateTime.now().difference(_startTime);
    try {
      await _firebaseService.updatePostGameStats(
        finalScore: score,
        playtime: playtime,
        gameType: GameType.tetris,
      );
    } catch (e) {
      print("Не удалось сохранить статистику: $e");
    }
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      showGameOverDialog(
        title: l10n.gameOver,
        content: l10n.yourScore(_game.score),
        onPlayAgain: _startGame,
        onBackToMenu: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: GameBoardDisplay(
                            grid: _game.grid,
                            currentPiece: _game.currentPiece,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: GameInfoPanel(
                            score: _game.score,
                            level: _game.level,
                            nextPiece: _game.nextPiece,
                            isPaused: _isPaused,
                            onPauseToggle: togglePause,
                            onRestart: _startGame,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IgnorePointer(
                    ignoring: _isPaused || _isGameOver,
                    child: Opacity(
                      // ИСПРАВЛЕНО: opacity теперь принимает double
                      opacity: (_isPaused || _isGameOver) ? 0.5 : 1.0,
                      child: GameControls(
                        onLeft: () => performMove(() => _game.moveLeft()),
                        onRight: () => performMove(() => _game.moveRight()),
                        onRotate: () => performMove(() => _game.rotate()),
                        onDown: () => performMove(() => _game.moveDown()),
                        onHardDrop: () => performMove(() => _game.hardDrop()),
                      ),
                    ),
                  ),
                ],
              ),
              // ИСПРАВЛЕНО: Добавлен вызов buildPauseMenu, если игра на паузе
              if (_isPaused) buildPauseMenu(context),
            ],
          ),
        ),
      ),
    );
  }
}