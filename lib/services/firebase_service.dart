// lib/services/firebase_service.dart

import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../common/enums.dart'; // ИСПРАВЛЕНИЕ: Добавлен импорт для GameType
import '../games/tetris/tetris_game_settings.dart';
import '../models/game_session.dart';
import '../models/player_stats.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '963185798546-7i25dlltca81djva5mjk5k2cf2obhv8b.apps.googleusercontent.com'
        : null,
  );

  // --- Auth Methods ---
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  String _generateNonce([int length = 32]) {
    final random = Random.secure();
    final values = List<int>.generate(length, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      await _checkAndCreateUserProfile(userCredential.user);
      return userCredential.user;
    } catch (e) {
      print("Критическая ошибка входа через Google: $e");
      rethrow;
    }
  }

  Future<User?> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = sha256.convert(utf8.encode(rawNonce)).toString();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName
        ],
        nonce: nonce,
      );
      final oauthProvider = OAuthProvider('apple.com');
      final oAuthCredential = oauthProvider.credential(
        idToken: credential.identityToken,
        rawNonce: rawNonce,
      );
      final userCredential = await _auth.signInWithCredential(oAuthCredential);
      await _checkAndCreateUserProfile(userCredential.user,
          appleFullName: credential.givenName);
      return userCredential.user;
    } catch (e) {
      print("Критическая ошибка входа через Apple: $e");
      rethrow;
    }
  }

  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      await _checkAndCreateUserProfile(userCredential.user);
      return userCredential.user;
    } catch (e) {
      print("Критическая ошибка анонимного входа: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // --- Player Profile & Stats Methods ---
  Future<void> _checkAndCreateUserProfile(User? user,
      {String? appleFullName}) async {
    if (user == null) return;
    final docRef = _firestore.collection('players').doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      final newStats = PlayerStats(
        playerName: user.displayName ??
            appleFullName ??
            'Player_${user.uid.substring(0, 5)}',
        avatarId: Random().nextInt(10000),
      );
      await docRef.set(newStats.toMap());
    }
  }

  Future<PlayerStats> loadPlayerStats() async {
    final user = _auth.currentUser;
    if (user == null) return PlayerStats();
    final doc = await _firestore.collection('players').doc(user.uid).get();
    return doc.exists ? PlayerStats.fromMap(doc.data()!) : PlayerStats();
  }

  Future<void> _runPlayerStatsTransaction(
      Function(PlayerStats) updateFunction) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final docRef = _firestore.collection('players').doc(user.uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      final currentStats = snapshot.exists
          ? PlayerStats.fromMap(snapshot.data()! as Map<String, dynamic>)
          : PlayerStats();
      updateFunction(currentStats);
      transaction.set(docRef, currentStats.toMap());
    });
  }

  Future<void> updatePostGameStats(
      {required int finalScore,
        required Duration playtime,
        required GameType gameType}) async {
    await _runPlayerStatsTransaction((currentStats) {
      currentStats.gamesPlayed += 1;
      currentStats.totalPlaytimeSeconds += playtime.inSeconds;
      currentStats.totalXp += finalScore;
      currentStats.level = (currentStats.totalXp ~/ 1000) + 1;

      if (gameType == GameType.tetris) {
        if (finalScore > currentStats.tetrisHighScore) {
          currentStats.tetrisHighScore = finalScore;
        }
      } else if (gameType == GameType.snake) {
        if (finalScore > currentStats.snakeHighScore) {
          currentStats.snakeHighScore = finalScore;
        }
      }
    });
  }

  Future<void> updatePvpResult(
      {required int totalScore,
        required bool victory,
        required GameType gameType}) async {
    await _runPlayerStatsTransaction((currentStats) {
      currentStats.gamesPlayed += 1;
      if (victory) {
        if (gameType == GameType.tetris) {
          currentStats.tetrisPvpWins += 1;
        } else if (gameType == GameType.snake) {
          currentStats.snakePvpWins += 1;
        }
        currentStats.totalXp += totalScore; // XP за очки в PvP
        currentStats.totalXp += 50; // Бонусные XP за победу
        currentStats.level = (currentStats.totalXp ~/ 1000) + 1;
      }
    });
  }

  Future<void> savePlayerProfile(PlayerStats stats) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore
        .collection('players')
        .doc(user.uid)
        .set(stats.toMap(), SetOptions(merge: true));
  }

  Future<List<PlayerStats>> getLeaderboard() async {
    final snapshot = await _firestore
        .collection('players')
        .orderBy('tetrisHighScore', descending: true)
        .limit(100)
        .get();
    return snapshot.docs.map((doc) => PlayerStats.fromMap(doc.data())).toList();
  }

  // --- НОВОЕ: Методы для онлайн-сессий ---

  /// Ищет открытую игру или создает новую.
  // --- ИЗМЕНЕНО: Метод теперь принимает настройки ---
  Future<String> findOrCreateGameSession(GameType gameType,
      {TetrisGameSettings? gameSettings}) async {
    final user = currentUser;
    if (user == null) throw Exception("User not logged in");

    final playerStats = await loadPlayerStats();

    final query = _firestore
        .collection('game_sessions')
        .where('gameType', isEqualTo: gameType.name)
        .where('status', isEqualTo: GameStatus.waiting.name)
        .where('player1Id', isNotEqualTo: user.uid)
        .limit(1);

    final availableSessions = await query.get();

    if (availableSessions.docs.isNotEmpty) {
      final sessionDoc = availableSessions.docs.first;
      try {
        await _firestore.runTransaction((transaction) async {
          final freshDoc = await transaction.get(sessionDoc.reference);
          if (freshDoc.data()?['status'] == GameStatus.waiting.name) {
            transaction.update(sessionDoc.reference, {
              'player2Id': user.uid,
              'player2Name': playerStats.playerName,
              'status': GameStatus.in_progress.name,
            });
          }
        });
        return sessionDoc.id;
      } catch (e) {
        return _createNewSession(gameType, user.uid, playerStats, gameSettings);
      }
    } else {
      return _createNewSession(gameType, user.uid, playerStats, gameSettings);
    }
  }

  // --- ИЗМЕНЕНО: Метод теперь принимает настройки ---
  Future<String> _createNewSession(GameType gameType, String userId,
      PlayerStats playerStats, TetrisGameSettings? gameSettings) async {
    final newSessionRef = _firestore.collection('game_sessions').doc();
    final initialGameState = _getInitialGameState(gameType, userId);

    final newSessionData = {
      'gameType': gameType.name,
      'status': GameStatus.waiting.name,
      'player1Id': userId,
      'player1Name': playerStats.playerName,
      'player2Id': null,
      'player2Name': null,
      'createdAt': FieldValue.serverTimestamp(),
      'gameState': initialGameState,
      // --- НОВОЕ: Сохраняем настройки в сессии ---
      'gameSettings': gameSettings?.toMap() ?? {},
      'winnerId': null,
    };

    await newSessionRef.set(newSessionData);
    return newSessionRef.id;
  }

  /// Генерирует начальное состояние для игры
  Map<String, dynamic> _getInitialGameState(
      GameType gameType, String player1Id) {
    if (gameType == GameType.snake) {
      return {
        'player1Snake': [{'x': 5, 'y': 10}],
        'player2Snake': [{'x': 15, 'y': 10}],
        'player1Direction': 'right',
        'player2Direction': 'left',
        'player1Food': {'x': 5, 'y': 5},
        'player2Food': {'x': 15, 'y': 15},
        'player1Score': 0,
        'player2Score': 0,
        'isGameOver': false,
      };
    }
    if (gameType == GameType.tetris) {
      return {
        'grid': List.generate(20, (_) => List.filled(10, null)),
        'currentPlayerId': player1Id, // Игрок 1 ходит первым
        'player1Score': 0,
        'player2Score': 0,
        'isGameOver': false,
        'lastMoveTimestamp': FieldValue.serverTimestamp(),
      };
    }
    return {};
  }

  /// Получает стрим обновлений игровой сессии в реальном времени
  Stream<DocumentSnapshot> getGameSessionStream(String sessionId) {
    return _firestore.collection('game_sessions').doc(sessionId).snapshots();
  }

  /// Обновляет конкретное действие игрока (например, направление)
  Future<void> updatePlayerAction(
      String sessionId, String field, dynamic value) async {
    await _firestore.collection('game_sessions').doc(sessionId).update({
      'gameState.$field': value,
    });
  }

  /// Завершает игру и объявляет победителя
  Future<void> setGameAsFinished(String sessionId, {String? winnerId}) async {
    await _firestore.collection('game_sessions').doc(sessionId).update({
      'status': GameStatus.finished.name,
      'winnerId': winnerId,
    });
  }
}