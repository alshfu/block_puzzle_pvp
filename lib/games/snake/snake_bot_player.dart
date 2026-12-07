// lib/games/snake/snake_bot_player.dart

import 'dart:math';

import '../../common/enums.dart'; // ИСПРАВЛЕНИЕ: Добавляем прямой импорт
import 'snake_pvp_game_logic.dart';

class SnakeBotPlayer {
  /// Determines and sets the next direction for the bot.
  void makeMove(SnakePvpGame game) {
    if (game.isGameOver) return;

    Point<int> head = game.botSnake.first;
    Point<int> food = game.botFood;

    // Get a list of safe directions
    List<Direction> possibleDirections = _getSafeDirections(game);

    if (possibleDirections.isEmpty) {
      // If there are no safe moves, the bot is trapped. Move forward.
      game.setBotDirection(game.botDirection);
      return;
    }

    // From the safe directions, choose the one that gets closer to the food
    Direction bestDirection = possibleDirections.first;
    double minDistance = double.infinity;

    for (var dir in possibleDirections) {
      Point<int> nextPos = _getNextPosition(head, dir);
      double distance = _distance(nextPos, food);
      if (distance < minDistance) {
        minDistance = distance;
        bestDirection = dir;
      }
    }

    game.setBotDirection(bestDirection);
  }

  /// Calculates the distance between two points.
  double _distance(Point<int> a, Point<int> b) {
    return sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));
  }

  /// Returns the next head position for a given direction.
  Point<int> _getNextPosition(Point<int> head, Direction direction) {
    switch (direction) {
      case Direction.up:
        return Point(head.x, head.y - 1);
      case Direction.down:
        return Point(head.x, head.y + 1);
      case Direction.left:
        return Point(head.x - 1, head.y);
      case Direction.right:
        return Point(head.x + 1, head.y);
    }
  }

  /// Returns a list of directions that do not lead to an immediate collision.
  List<Direction> _getSafeDirections(SnakePvpGame game) {
    List<Direction> safeDirections = [];
    Point<int> head = game.botSnake.first;

    for (var dir in Direction.values) {
      // Prevent moving in the opposite direction
      if (game.botDirection == Direction.up && dir == Direction.down) continue;
      if (game.botDirection == Direction.down && dir == Direction.up) continue;
      if (game.botDirection == Direction.left && dir == Direction.right)
        continue;
      if (game.botDirection == Direction.right && dir == Direction.left)
        continue;

      Point<int> nextPos = _getNextPosition(head, dir);

      // Check for collision with walls and both snakes
      if (nextPos.x >= 0 &&
          nextPos.x < SnakePvpGame.cols &&
          nextPos.y >= 0 &&
          nextPos.y < SnakePvpGame.rows &&
          !game.botSnake.contains(nextPos) &&
          !game.humanSnake.contains(nextPos)) {
        safeDirections.add(dir);
      }
    }
    return safeDirections;
  }
}