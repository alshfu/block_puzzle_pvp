// lib/games/snake/snake_game_settings.dart

/// Stores the settings for a Snake game session.
class SnakeGameSettings {
  /// If true, the field is borderless (the snake wraps around).
  final bool isBorderless;

  /// You can add more settings here in the future, like:
  // final double initialSpeed;
  // final bool obstaclesEnabled;

  const SnakeGameSettings({
    this.isBorderless = false, // Default to a walled field
  });
}