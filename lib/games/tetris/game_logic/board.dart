import 'dart:math';

import 'package:flutter/material.dart';

import '../tetris_game_settings.dart';
import 'piece.dart';

class GameBoard {
  static const int rows = 20;
  static const int cols = 10;
  static const int maxLevel = 15; // Max level for garbage lines

  final TetrisGameSettings settings; // Store settings

  late List<List<Color?>> grid;
  late Piece currentPiece;
  late Piece nextPiece;

  int score = 0;
  int level = 1;
  int linesCleared = 0;
  bool _isGameOver = false;
  int _piecesPlacedCount = 0; // Counter for garbage line logic

  final List<Tetromino> _bag = [];
  final Random _random = Random();

  Function? onPiecePlaced;
  Function(int)? onLinesCleared;

  GameBoard({required this.settings}) {
    final startLevel = settings.startingLevel;

    grid = List.generate(rows, (_) => List.generate(cols, (_) => null));
    level = startLevel;
    linesCleared = (startLevel - 1) * 10;
    score = 0;
    _isGameOver = false;
    _piecesPlacedCount = 0;

    _fillAndShuffleBag();
    nextPiece = _createNewPiece();
    _spawnNewPiece();
  }

  void _fillAndShuffleBag() {
    _bag.clear();
    _bag.addAll(Tetromino.values);
    _bag.shuffle(_random);
  }

  void _spawnNewPiece() {
    if (_isGameOver) return;

    currentPiece = nextPiece;
    currentPiece.position = Point((cols / 2).floor() - 1, 0);

    nextPiece = _createNewPiece();

    if (!isValidPosition(currentPiece.position)) {
      _isGameOver = true;
    }
  }

  Piece _createNewPiece() {
    if (_bag.isEmpty) {
      _fillAndShuffleBag();
    }
    final type = _bag.removeAt(0);
    return Piece(type: type);
  }

  void moveDown() => _tryMove(const Point(0, 1));

  void moveLeft() => _tryMove(const Point(-1, 0));

  void moveRight() => _tryMove(const Point(1, 0));

  void rotate() {
    final originalShape =
    currentPiece.shape.map((row) => List<int>.from(row)).toList();
    currentPiece.rotate();
    if (!isValidPosition(currentPiece.position)) {
      currentPiece.shape = originalShape;
    }
  }

  void hardDrop() {
    while (isValidPosition(
        Point(currentPiece.position.x, currentPiece.position.y + 1))) {
      currentPiece.move(const Point(0, 1));
    }
    _placePiece();
  }

  void _tryMove(Point<int> direction) {
    Point<int> newPosition = Point(currentPiece.position.x + direction.x,
        currentPiece.position.y + direction.y);
    if (isValidPosition(newPosition)) {
      currentPiece.position = newPosition;
    } else if (direction.y == 1) {
      _placePiece();
    }
  }

  bool isValidPosition(Point<int> pos) {
    for (int y = 0; y < currentPiece.shape.length; y++) {
      for (int x = 0; x < currentPiece.shape[y].length; x++) {
        if (currentPiece.shape[y][x] == 1) {
          int newX = pos.x + x;
          int newY = pos.y + y;
          if (newX < 0 ||
              newX >= cols ||
              newY >= rows ||
              (newY >= 0 && grid[newY][newX] != null)) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void _placePiece() {
    for (int y = 0; y < currentPiece.shape.length; y++) {
      for (int x = 0; x < currentPiece.shape[y].length; x++) {
        if (currentPiece.shape[y][x] == 1) {
          int boardY = currentPiece.position.y + y;
          if (boardY >= 0 && boardY < rows) {
            grid[boardY][currentPiece.position.x + x] = currentPiece.color;
          }
        }
      }
    }

    _piecesPlacedCount++;

    int clearedCount = _clearLines();
    if (clearedCount > 0 && onLinesCleared != null) {
      onLinesCleared!(clearedCount);
    }

    // --- ИСПРАВЛЕНИЕ НАЧАЛО ---
    // Логика добавления мусорных линий.
    // Условие "level >= maxLevel" убрано, чтобы механика работала на любом уровне.
    if (settings.enableGarbageLines &&
        _piecesPlacedCount > 0 &&
        _piecesPlacedCount % 7 == 0) {
      addGarbageLines(1);
    }
    // --- ИСПРАВЛЕНИЕ КОНЕЦ ---

    if (onPiecePlaced != null) {
      onPiecePlaced!();
    } else {
      _spawnNewPiece();
    }
  }

  int _clearLines() {
    int lines = 0;
    for (int y = rows - 1; y >= 0; y--) {
      if (!grid[y].contains(null)) {
        lines++;
        for (int r = y; r > 0; r--) {
          grid[r] = List.from(grid[r - 1]);
        }
        grid[0] = List.generate(cols, (_) => null);
        y++;
      }
    }
    if (lines > 0) {
      const scoreValues = [100, 300, 500, 800]; // Очки за 1, 2, 3, 4 линии
      final scoreIndex = min(lines - 1, scoreValues.length - 1);
      score += scoreValues[scoreIndex] * level;

      linesCleared += lines;
      level = min(maxLevel, (linesCleared ~/ 10) + 1);

      // Логика гравитации блоков
      if (settings.enableBlockGravity) {
        _applyGravity();
      }
    }
    return lines;
  }

  // Новая логика гравитации
  void _applyGravity() {
    for (int c = 0; c < cols; c++) {
      int emptyRow = -1;
      for (int r = rows - 1; r >= 0; r--) {
        if (grid[r][c] == null) {
          if (emptyRow == -1) {
            emptyRow = r;
          }
        } else if (emptyRow != -1) {
          grid[emptyRow][c] = grid[r][c];
          grid[r][c] = null;
          emptyRow--;
        }
      }
    }
  }

  // Обновленная логика добавления мусорных линий
  void addGarbageLines(int lineCount) {
    if (_isGameOver) return;

    for (int i = 0; i < lineCount; i++) {
      if (grid[0].any((cell) => cell != null)) {
        _isGameOver = true;
        return;
      }

      for (int r = 1; r < rows; r++) {
        grid[r - 1] = List.from(grid[r]);
      }

      List<Color?> newLine = List.generate(cols, (_) => Colors.grey.shade700);
      newLine[_random.nextInt(cols)] = null;
      grid[rows - 1] = newLine;
    }

    while (!isValidPosition(currentPiece.position)) {
      currentPiece.position =
          Point(currentPiece.position.x, currentPiece.position.y - 1);
      if (currentPiece.position.y < -currentPiece.shape.length) {
        _isGameOver = true;
        return;
      }
    }
  }

  bool isGameOver() => _isGameOver;

  void setGameOver(bool value) {
    _isGameOver = value;
  }
}