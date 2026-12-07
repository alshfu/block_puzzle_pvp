// lib/screens/matchmaking_screen.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Вам нужно будет создать эти экраны для сетевой игры
import '../games/snake/snake_network_pvp_screen.dart';
import '../games/tetris/tetris_network_pvp_screen.dart';
import '../common/enums.dart';
import '../l10n/app_localizations.dart'; // ДОБАВЛЕН ИМПОРТ
import '../games/tetris/tetris_game_settings.dart';
import '../models/game_session.dart';
import '../services/firebase_service.dart';

class MatchmakingScreen extends StatefulWidget {
  final GameType gameType;
  // --- НОВОЕ: Принимаем настройки игры ---
  final TetrisGameSettings? gameSettings;

  const MatchmakingScreen({
    super.key,
    required this.gameType,
    this.gameSettings, // Может быть null для Змейки
  });

  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends State<MatchmakingScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  StreamSubscription? _sessionSubscription;

  @override
  void initState() {
    super.initState();
    _findGame();
  }

  Future<void> _findGame() async {
    try {
      // --- ИЗМЕНЕНО: Передаем настройки в сервис ---
      final sessionId = await _firebaseService.findOrCreateGameSession(
        widget.gameType,
        gameSettings: widget.gameSettings,
      );
      if (!mounted) return;

      // Слушаем изменения в сессии
      _sessionSubscription = _firebaseService.getGameSessionStream(sessionId).listen((snapshot) {
        if (!snapshot.exists || snapshot.data() == null) {
          if (mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Поиск отменен.")),
            );
          }
          return;
        }

        final session = GameSession.fromMap(snapshot.id, snapshot.data() as Map<String, dynamic>);

        // Если игра началась (нашелся второй игрок), переходим на экран игры
        if (session.status == GameStatus.in_progress) {
          _navigateToGame(session);
        }
      });
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Ошибка поиска игры: $e")),
        );
      }
    }
  }

  void _navigateToGame(GameSession session) {
    _sessionSubscription?.cancel(); // Перестаем слушать
    if (!mounted) return;

    Widget gameScreen;
    if (session.gameType == GameType.snake.name) {
      gameScreen = SnakeNetworkPvpScreen(sessionId: session.id);
    } else if (session.gameType == GameType.tetris.name) {
      gameScreen = TetrisNetworkPvpScreen(sessionId: session.id);
    } else {
      Navigator.of(context).pop();
      return;
    }

    // Заменяем экран поиска на экран игры, чтобы нельзя было вернуться назад
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => gameScreen),
    );
  }

  @override
  void dispose() {
    _sessionSubscription?.cancel();
    // TODO: Реализовать отмену поиска (удаление сессии, если вы player1)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.findOpponent),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              l10n.searchingForOpponent,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(l10n.cancel),
            )
          ],
        ),
      ),
    );
  }
}