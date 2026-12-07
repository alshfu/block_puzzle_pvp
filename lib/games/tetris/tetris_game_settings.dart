// lib/games/tetris/tetris_game_settings.dart

/// Stores the settings for a Tetris game session.
class TetrisGameSettings {
  /// The level to start the game from.
  final int startingLevel;

  /// If true, garbage lines will be added at the highest level.
  final bool enableGarbageLines;

  /// If true, unsupported blocks will fall down after a line clear.
  final bool enableBlockGravity;

  const TetrisGameSettings({
    this.startingLevel = 1, // Default to level 1
    this.enableGarbageLines = false,
    this.enableBlockGravity = false,
  });

  // --- НОВОЕ: Методы для сериализации ---

  /// Creates a TetrisGameSettings object from a map (e.g., from Firestore).
  factory TetrisGameSettings.fromMap(Map<String, dynamic> map) {
    return TetrisGameSettings(
      startingLevel: map['startingLevel'] ?? 1,
      enableGarbageLines: map['enableGarbageLines'] ?? false,
      enableBlockGravity: map['enableBlockGravity'] ?? false,
    );
  }

  /// Converts the settings object to a map for storing in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'startingLevel': startingLevel,
      'enableGarbageLines': enableGarbageLines,
      'enableBlockGravity': enableBlockGravity,
    };
  }
}