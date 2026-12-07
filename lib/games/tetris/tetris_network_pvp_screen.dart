// lib/games/tetris/tetris_network_pvp_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/game_session.dart';
import '../../services/firebase_service.dart';
import '../../widgets/game_controls.dart';
import 'widgets/game_board_display.dart';
import 'widgets/pvp_info_panel.dart';
import 'game_logic/piece.dart';
import '../../common/enums.dart';

class TetrisNetworkPvpScreen extends StatefulWidget {
  final String sessionId;
  const TetrisNetworkPvpScreen({super.key, required this.sessionId});

  @override
  State<TetrisNetworkPvpScreen> createState() => _TetrisNetworkPvpScreenState();
}

class _TetrisNetworkPvpScreenState extends State<TetrisNetworkPvpScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = _firebaseService.currentUser?.uid;
  }

  /// Отправляет намерение игрока на сервер (в Cloud Function).
  void _sendMoveIntent(String moveType) {
    // В реальном приложении этот метод будет вызывать Cloud Function,
    // которая безопасно обновит состояние игры.
    // Сейчас мы просто выводим в консоль для демонстрации.
    print("Отправка действия: $moveType для сессии ${widget.sessionId}");

    // Пример того, как это могло бы работать с Cloud Function:
    // _firebaseService.updatePlayerAction(widget.sessionId, 'lastMove', {
    //   'playerId': _userId,
    //   'move': moveType,
    //   'timestamp': FieldValue.serverTimestamp(),
    // });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('${l10n.tetris} - Online (В разработке)'),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firebaseService.getGameSessionStream(widget.sessionId),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data?.data() == null) {
            return const Center(child: CircularProgressIndicator());
          }
          // ИСПРАВЛЕНИЕ: Получаем ID из самого документа (snapshot.data!.id)
          final session = GameSession.fromMap(snapshot.data!.id, snapshot.data!.data() as Map<String, dynamic>);
          final gameState = session.gameState;
          final bool isMyTurn = gameState['currentPlayerId'] == _userId;


          // --- Парсинг состояния игры из gameState ---
          // ВАЖНО: Текущая реализация `_getInitialGameState` для Тетриса
          // слишком проста. Для полноценной игры здесь нужно будет парсить
          // сетку, текущую фигуру, следующие фигуры и т.д.
          // Ниже приведен пример того, как это могло бы выглядеть.

          // Заглушки, так как в gameState пока нет этих данных
          final grid = List.generate(20, (_) => List.generate(10, (_) => null as Color?));
          final currentPiece = Piece(type: Tetromino.T); // Пример
          final humanNextPiece = Piece(type: Tetromino.I); // Пример
          final botNextPiece = Piece(type: Tetromino.O); // Пример
          final score = gameState['player1Score'] ?? 0;

          return Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: GameBoardDisplay(
                        grid: grid,
                        currentPiece: currentPiece,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: PvpInfoPanel(
                        score: score,
                        currentPlayer: isMyTurn ? PlayerType.human : PlayerType.bot,
                        humanNextPiece: humanNextPiece,
                        botNextPiece: botNextPiece,
                        isPaused: false,
                        onPauseToggle: () {},
                      ),
                    ),
                  ],
                ),
              ),
              IgnorePointer(
                ignoring: !isMyTurn,
                child: Opacity(
                  opacity: isMyTurn ? 1.0 : 0.5,
                  child: GameControls(
                    onLeft: () => _sendMoveIntent('moveLeft'),
                    onRight: () => _sendMoveIntent('moveRight'),
                    onRotate: () => _sendMoveIntent('rotate'),
                    onDown: () => _sendMoveIntent('moveDown'),
                    onHardDrop: () => _sendMoveIntent('hardDrop'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}