// lib/games/snake/snake_game_logic.dart

import 'dart:math';

import '../../common/enums.dart';
import 'snake_game_settings.dart';

class SnakeGame {
  static const int rows = 20;
  static const int cols = 20;

  final SnakeGameSettings settings;

  late List<Point<int>> snake;
  late Point<int> food;
  Direction direction = Direction.right;
  bool isGameOver = false;
  int score = 0;

  final Random _random = Random();

  SnakeGame({required this.settings}) {
    startGame();
  }

  void startGame() {
    snake = [const Point(cols ~/ 2, rows ~/ 2)];
    direction = Direction.right;
    isGameOver = false;
    score = 0;
    _placeFood();
  }

  void _placeFood() {
    while (true) {
      food = Point(_random.nextInt(cols), _random.nextInt(rows));
      if (!snake.contains(food)) {
        break;
      }
    }
  }

  void update() {
    if (isGameOver) return;

    final Point<int> head = snake.first;
    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    if (settings.isBorderless) {
      if (newHead.x < 0) newHead = Point(cols - 1, newHead.y);
      if (newHead.x >= cols) newHead = Point(0, newHead.y);
      if (newHead.y < 0) newHead = Point(newHead.x, rows - 1);
      if (newHead.y >= rows) newHead = Point(newHead.x, 0);
    }

    if (!settings.isBorderless &&
        (newHead.x < 0 ||
            newHead.x >= cols ||
            newHead.y < 0 ||
            newHead.y >= rows)) {
      isGameOver = true;
      return;
    }

    if (snake.contains(newHead)) {
      isGameOver = true;
      return;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      score++;
      _placeFood();
    } else {
      snake.removeLast();
    }
  }

  void changeDirection(Direction newDirection) {
    if (direction == Direction.up && newDirection == Direction.down) return;
    if (direction == Direction.down && newDirection == Direction.up) return;
    if (direction == Direction.left && newDirection == Direction.right) return;
    if (direction == Direction.right && newDirection == Direction.left) return;
    direction = newDirection;
  }
}