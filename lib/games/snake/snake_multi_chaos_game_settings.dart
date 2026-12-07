// lib/games/snake/snake_multi_chaos_game_settings.dart

/// Stores the settings for the Multi-Snake Chaos game mode.
class SnakeMultiChaosGameSettings {
  final int gridSize; // e.g., 100
  final int numberOfSnakes; // e.g., 10
  final int initialSnakeLength; // e.g., 3
  final int foodSpawnRate; // How many food items are on the board at once

  const SnakeMultiChaosGameSettings({
    this.gridSize = 100,
    this.numberOfSnakes = 10,
    this.initialSnakeLength = 3,
    this.foodSpawnRate = 20, // Example: 20 food items
  });
}