// lib/games/snake/snake_pvp_game_logic.dart

import 'dart:math';

import '../../common/enums.dart';
import 'snake_game_settings.dart';

class SnakePvpGame {
  static const int rows = 20;
  static const int cols = 20;

  final SnakeGameSettings settings;

  late List<Point<int>> humanSnake;
  late List<Point<int>> botSnake;
  late Point<int> humanFood;
  late Point<int> botFood;

  Direction humanDirection = Direction.right;
  Direction botDirection = Direction.left;

  bool isGameOver = false;
  PlayerType? winner;

  int humanScore = 0;
  int botScore = 0;

  final Random _random = Random();

  SnakePvpGame({required this.settings}) {
    startGame();
  }

  void startGame() {
    humanSnake = [const Point(cols ~/ 4, rows ~/ 2)];
    botSnake = [const Point(cols * 3 ~/ 4, rows ~/ 2)];

    humanDirection = Direction.right;
    botDirection = Direction.left;

    isGameOver = false;
    winner = null;
    humanScore = 0;
    botScore = 0;

    humanFood = const Point(-1, -1);
    botFood = const Point(-1, -1);

    _placeFood(PlayerType.human);
    _placeFood(PlayerType.bot);
  }

  void _placeFood(PlayerType player) {
    Point<int> newFood;
    while (true) {
      newFood = Point(_random.nextInt(cols), _random.nextInt(rows));
      if (!humanSnake.contains(newFood) &&
          !botSnake.contains(newFood) &&
          newFood != humanFood &&
          newFood != botFood) {
        break;
      }
    }
    if (player == PlayerType.human) {
      humanFood = newFood;
    } else {
      botFood = newFood;
    }
  }

  void setBotDirection(Direction newDirection) {
    botDirection = newDirection;
  }

  void changeHumanDirection(Direction newDirection) {
    if (humanDirection == Direction.up && newDirection == Direction.down) return;
    if (humanDirection == Direction.down && newDirection == Direction.up) return;
    if (humanDirection == Direction.left && newDirection == Direction.right) return;
    if (humanDirection == Direction.right && newDirection == Direction.left) return;
    humanDirection = newDirection;
  }

  void update() {
    if (isGameOver) return;
    _moveSnake(PlayerType.human);
    if (isGameOver) return;
    _moveSnake(PlayerType.bot);
  }

  void _moveSnake(PlayerType player) {
    final snake = (player == PlayerType.human) ? humanSnake : botSnake;
    final direction = (player == PlayerType.human) ? humanDirection : botDirection;
    final food = (player == PlayerType.human) ? humanFood : botFood;
    final otherSnake = (player == PlayerType.human) ? botSnake : humanSnake;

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

    bool collisionDetected = false;
    if (!settings.isBorderless &&
        (newHead.x < 0 || newHead.x >= cols || newHead.y < 0 || newHead.y >= rows)) {
      collisionDetected = true;
    }
    if (snake.contains(newHead) || otherSnake.contains(newHead)) {
      collisionDetected = true;
    }

    if (collisionDetected) {
      isGameOver = true;
      if (humanScore > botScore) {
        winner = PlayerType.human;
      } else if (botScore > humanScore) {
        winner = PlayerType.bot;
      } else {
        winner = null;
      }
      return;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      if (player == PlayerType.human) {
        humanScore++;
      } else {
        botScore++;
      }
      _placeFood(player);
    } else {
      snake.removeLast();
    }
  }
}