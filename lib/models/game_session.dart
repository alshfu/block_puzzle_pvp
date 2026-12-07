// lib/models/game_session.dart

// Enum для отслеживания статуса игры
enum GameStatus { waiting, in_progress, finished }

class GameSession {
  final String id;
  final String gameType; // 'tetris' или 'snake'
  final GameStatus status;

  // Информация об игроках
  final String player1Id;
  final String? player2Id;
  final String player1Name;
  final String? player2Name;

  // Состояние игры, которое будет постоянно обновляться
  final Map<String, dynamic> gameState;

  // --- НОВОЕ: Настройки игры ---
  final Map<String, dynamic> gameSettings;

  final String? winnerId;
  final DateTime createdAt;

  GameSession({
    required this.id,
    required this.gameType,
    required this.status,
    required this.player1Id,
    this.player2Id,
    required this.player1Name,
    this.player2Name,
    required this.gameState,
    required this.gameSettings, // Добавлено в конструктор
    this.winnerId,
    required this.createdAt,
  });

  // Метод для преобразования данных из Firestore в наш объект
  factory GameSession.fromMap(String id, Map<String, dynamic> map) {
    return GameSession(
      id: id,
      gameType: map['gameType'],
      status: GameStatus.values.firstWhere((e) => e.name == map['status']),
      player1Id: map['player1Id'],
      player2Id: map['player2Id'],
      player1Name: map['player1Name'],
      player2Name: map['player2Name'],
      gameState: map['gameState'] as Map<String, dynamic>,
      // --- НОВОЕ: Читаем настройки из карты ---
      gameSettings: map['gameSettings'] as Map<String, dynamic>? ?? {},
      winnerId: map['winnerId'],
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }
}