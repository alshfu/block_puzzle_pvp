import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../game_logic/board.dart';

mixin TetrisGameMixin<T extends StatefulWidget> on State<T> {
  // --- Абстрактный контракт ---
  // Классы, использующие миксин, ДОЛЖНЫ предоставить эти реализации.
  @protected
  GameBoard get game; // Доступ к игровой логике

  @protected
  FocusNode get focusNode; // Доступ к узлу фокуса

  @protected
  bool get isGameOver; // Чтение состояния "игра окончена"

  @protected
  bool get isPaused; // Чтение состояния паузы

  @protected
  set isPaused(bool value); // Запись состояния паузы

  @protected
  Timer? timer; // Доступ к таймеру

  // Абстрактные методы для специфичных игровых действий
  @protected
  void restartTimer();

  @protected
  void performMove(VoidCallback moveFunction);

  // --- Публичные методы, предоставляемые миксином ---

  /// Обрабатывает нажатия клавиш
  void handleKeyEvent(KeyEvent event) {
    // Миксин теперь использует свои абстрактные геттеры, которые
    // будут реализованы в классе State.
    if (event is! KeyDownEvent || isPaused || isGameOver) return;

    final move = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => () => game.moveLeft(),
      LogicalKeyboardKey.arrowRight => () => game.moveRight(),
      LogicalKeyboardKey.arrowDown => () => game.moveDown(),
      LogicalKeyboardKey.arrowUp => () => game.rotate(),
      LogicalKeyboardKey.space => () => game.hardDrop(),
      _ => null,
    };
    if (move != null) performMove(move);
  }

  /// Переключает состояние паузы
  void togglePause() {
    if (isGameOver) return;
    // Используем setState, который доступен миксину через `on State<T>`
    setState(() {
      isPaused = !isPaused; // Используем абстрактный сеттер
      if (isPaused) {
        timer?.cancel();
      } else {
        restartTimer();
        FocusScope.of(context).requestFocus(focusNode);
      }
    });
  }

  // --- Общие виджеты ---

  /// Строит оверлей меню паузы
  Widget buildPauseMenu(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.paused,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 10, color: Colors.blueAccent)],
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              onPressed: togglePause,
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.resume),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop(); // Возвращаемся в главное меню
              },
              icon: const Icon(Icons.exit_to_app),
              label: Text(l10n.backToMenu),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Показывает диалог "Игра окончена"
  void showGameOverDialog({
    required String title,
    required String content,
    required VoidCallback onPlayAgain,
    required VoidCallback onBackToMenu,
  }) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(title, style: TextStyle(color: Colors.red.shade400)),
        content: Text(content),
        actions: <Widget>[
          TextButton(
            child: Text(l10n.playAgain),
            onPressed: () {
              Navigator.of(ctx).pop();
              Future.microtask(() {
                onPlayAgain();
                if (mounted) {
                  FocusScope.of(this.context).requestFocus(focusNode);
                }
              });
            },
          ),
          TextButton(
            child: Text(l10n.backToMenu),
            onPressed: () {
              Navigator.of(ctx).pop();
              onBackToMenu();
            },
          ),
        ],
      ),
    );
  }
}
