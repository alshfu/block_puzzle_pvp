// lib/games/snake/snake_multi_chaos_game_logic.dart

import 'dart:math';
import 'package:flutter/material.dart'; // Для Color
import '../../common/enums.dart'; // Для Direction
import 'snake_multi_chaos_game_settings.dart';

// Класс для представления отдельной змейки
class Snake {
  final String id;
  List<Point<int>> body;
  Direction direction;
  Color color;
  bool isAlive;
  int score; // Длина змейки

  Snake({
    required this.id,
    required this.body,
    required this.direction,
    required this.color,
    this.isAlive = true,
    this.score = 0,
  });

  // Метод для получения головы змейки
  Point<int> get head => body.first;

  // Метод для проверки, содержит ли змейка данную точку
  bool contains(Point<int> point) => body.contains(point);
}

// Класс для представления еды
class Food {
  Point<int> position;
  Color color;

  Food({required this.position, required this.color});
}

class MultiSnakeChaosGame {
  final SnakeMultiChaosGameSettings settings;

  late List<Snake> snakes;
  late List<Food> foodItems;
  late Snake? playerSnake; // Змейка, управляемая игроком (если есть)

  final Random _random = Random();

  MultiSnakeChaosGame({required this.settings}) {
    startGame();
  }

  void startGame() {
    snakes = [];
    foodItems = [];
    playerSnake = null; // Сбрасываем игрока

    // Создаем змейку игрока
    _spawnSnake(isPlayer: true);

    // Создаем змеек-ботов
    for (int i = 0; i < settings.numberOfSnakes - 1; i++) {
      _spawnSnake(isPlayer: false);
    }

    _placeInitialFood();
  }

  // Вспомогательная функция для генерации случайного цвета
  Color _generateRandomColor() {
    return Color.fromARGB(
      255,
      _random.nextInt(200) + 50, // Избегаем слишком темных цветов
      _random.nextInt(200) + 50,
      _random.nextInt(200) + 50,
    );
  }

  void _spawnSnake({required bool isPlayer}) {
    Point<int> startPos;
    Direction startDir;
    Color snakeColor;
    String snakeId;

    // Пытаемся найти свободное место для новой змейки
    int attempts = 0;
    bool placed = false;
    while (!placed && attempts < 100) {
      startPos = Point(_random.nextInt(settings.gridSize), _random.nextInt(settings.gridSize));
      // Проверяем, не пересекается ли начальная позиция с уже существующими змейками
      bool collision = false;
      for (var s in snakes) {
        if (s.contains(startPos)) {
          collision = true;
          break;
        }
      }
      if (!collision) {
        placed = true;
        // Определяем случайное начальное направление
        startDir = Direction.values[_random.nextInt(Direction.values.length)];
        snakeColor = isPlayer ? Colors.lightGreenAccent : _generateRandomColor();
        snakeId = isPlayer ? 'player' : 'bot_${snakes.length}';

        List<Point<int>> initialBody = [startPos];
        // Добавляем начальную длину
        for (int i = 1; i < settings.initialSnakeLength; i++) {
          Point<int> prevSegment = initialBody.last;
          Point<int> nextSegment;
          switch (startDir) {
            case Direction.up:
              nextSegment = Point(prevSegment.x, prevSegment.y + 1);
              break;
            case Direction.down:
              nextSegment = Point(prevSegment.x, prevSegment.y - 1);
              break;
            case Direction.left:
              nextSegment = Point(prevSegment.x + 1, prevSegment.y);
              break;
            case Direction.right:
              nextSegment = Point(prevSegment.x - 1, prevSegment.y);
              break;
          }
          // Убедимся, что сегмент не выходит за границы, если это важно для начальной генерации
          nextSegment = _wrapAround(nextSegment);
          initialBody.add(nextSegment);
        }

        final newSnake = Snake(
          id: snakeId,
          body: initialBody,
          direction: startDir,
          color: snakeColor,
          score: settings.initialSnakeLength,
        );
        snakes.add(newSnake);
        if (isPlayer) {
          playerSnake = newSnake;
        }
        break;
      }
      attempts++;
    }
    if (!placed) {
      print("Не удалось разместить змейку после $attempts попыток.");
    }
  }


  void _placeInitialFood() {
    for (int i = 0; i < settings.foodSpawnRate; i++) {
      _placeFood();
    }
  }

  void _placeFood() {
    Point<int> newFoodPos;
    bool placed = false;
    int attempts = 0;
    while (!placed && attempts < 100) {
      newFoodPos = Point(_random.nextInt(settings.gridSize), _random.nextInt(settings.gridSize));
      bool collision = false;
      // Проверяем, не пересекается ли еда с змейками или другой едой
      for (var s in snakes) {
        if (s.contains(newFoodPos)) {
          collision = true;
          break;
        }
      }
      if (!collision) {
        for (var f in foodItems) {
          if (f.position == newFoodPos) {
            collision = true;
            break;
          }
        }
      }
      if (!collision) {
        foodItems.add(Food(position: newFoodPos, color: Colors.red));
        placed = true;
      }
      attempts++;
    }
  }

  void update() {
    // Удаляем мертвых змеек
    snakes.removeWhere((s) => !s.isAlive);

    if (snakes.isEmpty) {
      // Все змейки мертвы, игра окончена
      return;
    }

    // Обновляем каждую живую змейку
    for (var snake in List.from(snakes)) { // Используем List.from, чтобы избежать ConcurrentModificationError
      if (!snake.isAlive) continue;

      Point<int> oldHead = snake.head;
      Point<int> newHead = _getNextPosition(oldHead, snake.direction);

      // Обработка выхода за границы поля (бесшовное поле)
      newHead = _wrapAround(newHead);

      // Проверка столкновений
      bool ateFood = false;
      for (int i = 0; i < foodItems.length; i++) {
        if (newHead == foodItems[i].position) {
          snake.body.insert(0, newHead);
          snake.score++;
          foodItems.removeAt(i);
          _placeFood(); // Размещаем новую еду
          ateFood = true;
          break;
        }
      }

      if (!ateFood) {
        snake.body.insert(0, newHead);
        snake.body.removeLast(); // Змейка не выросла
      }

      // Проверка столкновений с другими змейками и собой
      _handleCollisions(snake);
    }
  }

  Point<int> _wrapAround(Point<int> pos) {
    int newX = pos.x;
    int newY = pos.y;
    if (newX < 0) newX = settings.gridSize - 1;
    if (newX >= settings.gridSize) newX = 0;
    if (newY < 0) newY = settings.gridSize - 1;
    if (newY >= settings.gridSize) newY = 0;
    return Point(newX, newY);
  }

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

  void _handleCollisions(Snake currentSnake) {
    if (!currentSnake.isAlive) return;

    Point<int> head = currentSnake.head;

    // Столкновение с собой
    if (currentSnake.body.sublist(1).contains(head)) {
      currentSnake.isAlive = false;
      return;
    }

    // Столкновение с другими змейками
    for (var otherSnake in List.from(snakes)) {
      if (currentSnake.id == otherSnake.id || !otherSnake.isAlive) continue;

      // Столкновение с головой другой змейки (лоб в лоб)
      if (head == otherSnake.head) {
        if (currentSnake.score > otherSnake.score) {
          otherSnake.isAlive = false;
          currentSnake.score += otherSnake.score; // Победитель поглощает проигравшего
          print('${currentSnake.id} съел ${otherSnake.id} (лоб в лоб)');
        } else if (otherSnake.score > currentSnake.score) {
          currentSnake.isAlive = false;
          otherSnake.score += currentSnake.score;
          print('${otherSnake.id} съел ${currentSnake.id} (лоб в лоб)');
        } else {
          // Одинаковая длина, обе погибают
          currentSnake.isAlive = false;
          otherSnake.isAlive = false;
          print('${currentSnake.id} и ${otherSnake.id} погибли (лоб в лоб, равная длина)');
        }
        return; // Обработано столкновение головы, выходим
      }

      // Столкновение с телом другой змейки
      if (otherSnake.body.contains(head)) {
        // Определяем, является ли столкновение "сбоку" (не в голову)
        // Это упрощенная логика, для точного "сбоку" нужно проверять направление движения
        // и относительное положение сегментов. Здесь просто "не голова".
        if (head != otherSnake.head) { // Если столкновение не с головой
          // Столкновение сбоку: маленькие змейки могут отбирать квадратики
          if (currentSnake.score < otherSnake.score) {
            // currentSnake меньше otherSnake, currentSnake отбирает квадратик
            if (otherSnake.body.length > settings.initialSnakeLength) { // Не даем змейке стать слишком короткой
              otherSnake.body.removeLast(); // otherSnake теряет сегмент
              otherSnake.score--;
              currentSnake.score++;
              currentSnake.body.add(currentSnake.body.last); // currentSnake получает сегмент
              print('${currentSnake.id} отобрал у ${otherSnake.id}');
            }
          } else {
            // Если currentSnake больше или равна, она врезалась в тело и погибает
            currentSnake.isAlive = false;
            print('${currentSnake.id} врезался в тело ${otherSnake.id} и погиб');
          }
        }
        return; // Обработано столкновение, выходим
      }
    }
  }

  // Метод для изменения направления змейки игрока
  void changePlayerSnakeDirection(Direction newDirection) {
    if (playerSnake == null || !playerSnake!.isAlive) return;

    // Предотвращаем движение в противоположном направлении
    if (playerSnake!.direction == Direction.up && newDirection == Direction.down) return;
    if (playerSnake!.direction == Direction.down && newDirection == Direction.up) return;
    if (playerSnake!.direction == Direction.left && newDirection == Direction.right) return;
    if (playerSnake!.direction == Direction.right && newDirection == Direction.left) return;

    playerSnake!.direction = newDirection;
  }

  // Простая логика для ботов (можно улучшить)
  void updateBotDirections() {
    for (var snake in snakes) {
      if (snake.id != 'player' && snake.isAlive) {
        // Простая стратегия: случайное изменение направления или движение к ближайшей еде
        if (_random.nextDouble() < 0.1) { // 10% шанс изменить направление
          Direction newDir = Direction.values[_random.nextInt(Direction.values.length)];
          // Избегаем разворота на 180 градусов
          if (!((snake.direction == Direction.up && newDir == Direction.down) ||
              (snake.direction == Direction.down && newDir == Direction.up) ||
              (snake.direction == Direction.left && newDir == Direction.right) ||
              (snake.direction == Direction.right && newDir == Direction.left))) {
            snake.direction = newDir;
          }
        }
        // Можно добавить логику движения к ближайшей еде
        // Point<int> head = snake.head;
        // Food? nearestFood;
        // double minDistance = double.infinity;
        // for (var food in foodItems) {
        //   double dist = _distance(head, food.position);
        //   if (dist < minDistance) {
        //     minDistance = dist;
        //     nearestFood = food;
        //   }
        // }
        // if (nearestFood != null) {
        //   // Простая логика: двигаться по X или Y к еде
        //   if (head.x != nearestFood.position.x) {
        //     snake.direction = head.x < nearestFood.position.x ? Direction.right : Direction.left;
        //   } else if (head.y != nearestFood.position.y) {
        //     snake.direction = head.y < nearestFood.position.y ? Direction.down : Direction.up;
        //   }
        // }
      }
    }
  }

  // Вспомогательная функция для расчета расстояния (для ИИ)
  double _distance(Point<int> p1, Point<int> p2) {
    return sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));
  }

  bool isGameOver() {
    // Игра заканчивается, когда остается только одна змейка (или ни одной)
    return snakes.where((s) => s.isAlive).length <= 1;
  }
}