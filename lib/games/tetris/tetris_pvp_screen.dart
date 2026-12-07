import 'dart:async';

import 'package:flutter/material.dart';

import '../../common/enums.dart'; // ADDED
import '../../l10n/app_localizations.dart';
import '../../services/firebase_service.dart';
import '../../widgets/game_controls.dart';
import 'common/tetris_game_mixin.dart';
import 'game_logic/board.dart'; // ADDED
import 'game_logic/bot_player.dart';
import 'game_logic/pvp_board.dart';
import 'tetris_game_settings.dart';
import 'widgets/game_board_display.dart';
import 'widgets/pvp_info_panel.dart';

class TetrisPvpScreen extends StatefulWidget {
  final TetrisGameSettings settings;

  const TetrisPvpScreen({super.key, required this.settings});

  @override
  State<TetrisPvpScreen> createState() => _TetrisPvpScreenState();
}

class _TetrisPvpScreenState extends State<TetrisPvpScreen>
    with TetrisGameMixin {
  // --- Реализация контракта TetrisGameMixin ---
  @override
  @protected
  GameBoard get game => _game.board;
  late SharedBoardPvpGame _game;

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

  // --- Конец реализации контракта ---

  late BotPlayer _bot;
  bool _isLoading = true;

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
    timer?.cancel();
    setState(() {
      _game = SharedBoardPvpGame(settings: widget.settings);
      _bot = BotPlayer();
      _isGameOver = false;
      _isPaused = false;
      _isLoading = false;
    });
    _handleTurnChange();
  }

  void _handleTurnChange() {
    if (game.isGameOver()) {
      _handleGameOver();
      return;
    }

    if (_game.currentPlayer == PlayerType.bot) {
      timer?.cancel();
      _makeBotMove();
    } else {
      restartTimer();
    }
  }

  @override
  @protected
  void restartTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (!isPaused && mounted) {
        performMove(() => _game.moveDown());
      }
    });
  }

  void _makeBotMove() {
    if (!mounted || isPaused || isGameOver) return;

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted || isPaused || isGameOver) return;

      setState(() {
        _bot.makeBestMove(_game.board);
        _handleTurnChange();
      });
    });
  }

  @override
  @protected
  void performMove(VoidCallback moveFunction) {
    if (isGameOver || isPaused || _game.currentPlayer != PlayerType.human)
      return;

    PlayerType playerBeforeMove = _game.currentPlayer;

    setState(() {
      moveFunction();
    });

    if (playerBeforeMove == PlayerType.human &&
        _game.currentPlayer == PlayerType.bot) {
      _handleTurnChange();
    } else if (game.isGameOver()) {
      _handleGameOver();
    }
  }

  Future<void> _handleGameOver() async {
    timer?.cancel();
    setState(() => _isGameOver = true);

    final loser = _game.currentPlayer;
    final winner =
    (loser == PlayerType.human) ? PlayerType.bot : PlayerType.human;

    FirebaseService().updatePvpResult(
      totalScore: _game.score,
      victory: winner == PlayerType.human,
      gameType: GameType.tetris,
    );

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      showGameOverDialog(
        title: winner == PlayerType.human ? l10n.victory : l10n.gameOver,
        content: "${l10n.score}: ${_game.score}",
        onPlayAgain: _startGame,
        onBackToMenu: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator()));
    }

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
                          child: PvpInfoPanel(
                            score: _game.score,
                            currentPlayer: _game.currentPlayer,
                            humanNextPiece: _game.humanNextPiece,
                            botNextPiece: _game.botNextPiece,
                            isPaused: _isPaused,
                            onPauseToggle: togglePause,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IgnorePointer(
                    ignoring: _isPaused ||
                        _isGameOver ||
                        _game.currentPlayer != PlayerType.human,
                    child: Opacity(
                      opacity: (_isPaused ||
                          _isGameOver ||
                          _game.currentPlayer != PlayerType.human)
                          ? 0.5
                          : 1.0,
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
              if (_isPaused) buildPauseMenu(context),
            ],
          ),
        ),
      ),
    );
  }
}