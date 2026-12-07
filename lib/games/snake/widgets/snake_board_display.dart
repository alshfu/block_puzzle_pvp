import 'dart:math';

import 'package:flutter/material.dart';

import '../snake_game_logic.dart';
import '../snake_pvp_game_logic.dart';
import '../snake_multi_chaos_game_logic.dart'; // ИМПОРТИРУЕМ НОВУЮ ЛОГИКУ

/// A generic widget to display the game board for any Snake game mode.
class SnakeBoardDisplay extends StatelessWidget {
  // Use 'dynamic' to accept any type of snake game logic
  final dynamic game;

  const SnakeBoardDisplay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final int rows, cols;
    List<Point<int>> humanSnake = [];
    List<Point<int>> botSnake = [];
    Point<int>? humanFood;
    Point<int>? botFood;
    List<Snake> allSnakes = []; // Для MultiSnakeChaosGame
    List<Food> allFood = []; // Для MultiSnakeChaosGame

    // Determine the game type and extract data accordingly
    if (game is SnakeGame) {
      rows = SnakeGame.rows;
      cols = SnakeGame.cols;
      humanSnake = game.snake;
      humanFood = game.food;
    } else if (game is SnakePvpGame) {
      rows = SnakePvpGame.rows;
      cols = SnakePvpGame.cols;
      humanSnake = game.humanSnake;
      botSnake = game.botSnake;
      humanFood = game.humanFood;
      botFood = game.botFood;
    } else if (game is MultiSnakeChaosGame) { // НОВАЯ ЛОГИКА
      rows = game.settings.gridSize;
      cols = game.settings.gridSize;
      allSnakes = game.snakes;
      allFood = game.foodItems;
    } else {
      // Fallback for an unknown game type
      return const Center(child: Text('Unknown Game Type'));
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade800, width: 2),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
        ),
        itemCount: rows * cols,
        itemBuilder: (context, index) {
          final col = index % cols;
          final row = index ~/ cols;
          final currentPoint = Point(col, row);

          Color color = Colors.grey.shade900; // Цвет фона по умолчанию

          // Логика для MultiSnakeChaosGame
          if (game is MultiSnakeChaosGame) {
            for (var snake in allSnakes) {
              if (snake.isAlive && snake.contains(currentPoint)) {
                color = snake.color;
                // Отдельно выделяем голову
                if (currentPoint == snake.head) {
                  color = snake.color.withOpacity(0.8); // Чуть темнее/светлее для головы
                }
                break; // Точка занята змейкой, дальше не ищем
              }
            }
            for (var food in allFood) {
              if (currentPoint == food.position) {
                color = food.color;
                break; // Точка занята едой
              }
            }
          }
          // Существующая логика для SnakeGame и SnakePvpGame
          else {
            if (humanSnake.contains(currentPoint)) {
              color = currentPoint == humanSnake.first
                  ? Colors.lightGreenAccent
                  : Colors.green;
            } else if (botSnake.contains(currentPoint)) {
              color = currentPoint == botSnake.first
                  ? Colors.lightBlueAccent
                  : Colors.blue.shade700;
            } else if (currentPoint == humanFood) {
              color = Colors.red;
            } else if (currentPoint == botFood) {
              color = Colors.yellow;
            }
          }


          return Container(
            margin: const EdgeInsets.all(0.5),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        },
      ),
    );
  }
}