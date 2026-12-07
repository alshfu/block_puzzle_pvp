// lib/games/snake/snake_network_pvp_screen.dart

import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../common/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../models/game_session.dart';
import '../../services/firebase_service.dart';

class SnakeNetworkPvpScreen extends StatefulWidget {
  final String sessionId;
  const SnakeNetworkPvpScreen({super.key, required this.sessionId});

  @override
  State<SnakeNetworkPvpScreen> createState() => _SnakeNetworkPvpScreenState();
}

class _SnakeNetworkPvpScreenState extends State<SnakeNetworkPvpScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  StreamSubscription? _sessionSubscription;
  String? _userId;
  String? _myPlayerKey; // Будет 'player1' или 'player2'

  @override
  void initState() {
    super.initState();
    _userId = _firebaseService.currentUser?.uid;
    _listenToGameOver();
  }

  // Отдельный слушатель, чтобы показать диалог Game Over, не прерывая стрим в StreamBuilder
  void _listenToGameOver() {
    _sessionSubscription =
        _firebaseService.getGameSessionStream(widget.sessionId).listen((snapshot) {
          if (!mounted || !snapshot.exists) return;

          final session = GameSession.fromMap(snapshot.id, snapshot.data() as Map<String, dynamic>);
          if (session.status == GameStatus.finished) {
            _sessionSubscription?.cancel(); // Больше не нужно слушать
            _showGameOverDialog(session);
          }
        });
  }

  void _onDirectionChanged(Direction newDirection) {
    if (_myPlayerKey == null) return; // Ключ игрока еще не определен

    // Отправляем новое направление в Firestore.
    // ВАЖНО: В идеале, вся логика (движение, столкновения, счет)
    // должна выполняться в Cloud Function, а клиент лишь отправляет намерение.
    _firebaseService.updatePlayerAction(
      widget.sessionId,
      '${_myPlayerKey}Direction', // например, 'gameState.player1Direction'
      newDirection.name,
    );
  }

  Future<void> _showGameOverDialog(GameSession session) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    String title;
    if (session.winnerId == null) {
      title = l10n.draw;
    } else if (session.winnerId == _userId) {
      title = l10n.victory;
    } else {
      title = l10n.gameOver;
    }

    final p1Score = session.gameState['player1Score'] ?? 0;
    final p2Score = session.gameState['player2Score'] ?? 0;
    final content = "${session.player1Name}: $p1Score\n${session.player2Name}: $p2Score";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: Text(l10n.backToMenu),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sessionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('${l10n.snake} - Online'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Убираем кнопку "назад"
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firebaseService.getGameSessionStream(widget.sessionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data?.data() == null) {
            return Center(child: Text('Сессия игры не найдена.'));
          }

          // ИСПРАВЛЕНИЕ: Получаем ID из самого документа (snapshot.data!.id)
          final session = GameSession.fromMap(snapshot.data!.id, snapshot.data!.data() as Map<String, dynamic>);
          final gameState = session.gameState;

          // Определяем, кто мы: player1 или player2. Это нужно для отправки действий.
          if (_myPlayerKey == null) {
            if (session.player1Id == _userId) _myPlayerKey = 'player1';
            if (session.player2Id == _userId) _myPlayerKey = 'player2';
          }

          return Column(
            children: [
              _buildScorePanel(session),
              Expanded(
                child: GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy > 1) _onDirectionChanged(Direction.down);
                    else if (details.delta.dy < -1) _onDirectionChanged(Direction.up);
                  },
                  onHorizontalDragUpdate: (details) {
                    if (details.delta.dx > 1) _onDirectionChanged(Direction.right);
                    else if (details.delta.dx < -1) _onDirectionChanged(Direction.left);
                  },
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1.0, // Квадратное поле
                      child: _buildGameBoard(gameState),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScorePanel(GameSession session) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            '${session.player1Name}: ${session.gameState['player1Score'] ?? 0}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent),
          ),
          Text(
            '${session.player2Name ?? "..."}: ${session.gameState['player2Score'] ?? 0}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.lightBlueAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildGameBoard(Map<String, dynamic> gameState) {
    // Парсим состояние из gameState
    final List<Point<int>> p1Snake = (gameState['player1Snake'] as List<dynamic>?)
        ?.map((p) => Point<int>(p['x'], p['y']))
        .toList() ?? [];
    final List<Point<int>> p2Snake = (gameState['player2Snake'] as List<dynamic>?)
        ?.map((p) => Point<int>(p['x'], p['y']))
        .toList() ?? [];
    final Point<int>? p1Food = gameState['player1Food'] != null
        ? Point<int>(gameState['player1Food']['x'], gameState['player1Food']['y'])
        : null;
    final Point<int>? p2Food = gameState['player2Food'] != null
        ? Point<int>(gameState['player2Food']['x'], gameState['player2Food']['y'])
        : null;

    const int cols = 20; // Должно совпадать с логикой на сервере
    const int rows = 20;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade800, width: 2),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
        ),
        itemCount: rows * cols,
        itemBuilder: (context, index) {
          final col = index % cols;
          final row = index ~/ cols;
          final currentPoint = Point(col, row);
          Color color = Colors.grey.shade900;

          if (p1Snake.contains(currentPoint)) {
            color = currentPoint == p1Snake.first ? Colors.lightGreenAccent : Colors.green;
          } else if (p2Snake.contains(currentPoint)) {
            color = currentPoint == p2Snake.first ? Colors.lightBlueAccent : Colors.blue.shade700;
          } else if (currentPoint == p1Food) {
            color = Colors.red;
          } else if (currentPoint == p2Food) {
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
      ),
    );
  }
}