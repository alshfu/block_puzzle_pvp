import 'dart:convert';

class PlayerStats {
  String playerName;
  int level;
  int gamesPlayed;
  int totalPlaytimeSeconds;
  int totalXp;
  int avatarId;

  // Статистика для Тетриса
  int tetrisHighScore;
  int tetrisPvpWins;

  // НОВОЕ: Статистика для Змейки
  int snakeHighScore;
  int snakePvpWins;

  PlayerStats({
    this.playerName = 'Player',
    this.level = 1,
    this.gamesPlayed = 0,
    this.totalPlaytimeSeconds = 0,
    this.totalXp = 0,
    this.avatarId = 0,
    // Tetris
    this.tetrisHighScore = 0,
    this.tetrisPvpWins = 0,
    // Snake
    this.snakeHighScore = 0,
    this.snakePvpWins = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'playerName': playerName,
      'level': level,
      'gamesPlayed': gamesPlayed,
      'totalPlaytimeSeconds': totalPlaytimeSeconds,
      'totalXp': totalXp,
      'avatarId': avatarId,
      'tetrisHighScore': tetrisHighScore,
      'tetrisPvpWins': tetrisPvpWins, // Переименовано для ясности
      'snakeHighScore': snakeHighScore, // Добавлено
      'snakePvpWins': snakePvpWins, // Добавлено
    };
  }

  factory PlayerStats.fromMap(Map<String, dynamic> map) {
    return PlayerStats(
      playerName: map['playerName'] ?? 'Player',
      level: map['level'] ?? 1,
      gamesPlayed: map['gamesPlayed'] ?? 0,
      totalPlaytimeSeconds: map['totalPlaytimeSeconds'] ?? 0,
      totalXp: map['totalXp'] ?? 0,
      avatarId: map['avatarId'] ?? 0,
      tetrisHighScore: map['tetrisHighScore'] ?? 0,
      tetrisPvpWins: map['pvpWins'] ?? map['tetrisPvpWins'] ?? 0,
      // Обратная совместимость
      snakeHighScore: map['snakeHighScore'] ?? 0,
      snakePvpWins: map['snakePvpWins'] ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory PlayerStats.fromJson(String source) =>
      PlayerStats.fromMap(json.decode(source));
}
