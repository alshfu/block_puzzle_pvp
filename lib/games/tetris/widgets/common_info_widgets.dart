import 'package:flutter/material.dart';

import '../game_logic/piece.dart';

/// Общий виджет для отображения следующей фигуры в фиксированной сетке 4x4.
class NextPiecePreview extends StatelessWidget {
  final Piece piece;

  const NextPiecePreview({
    super.key,
    required this.piece,
  });

  @override
  Widget build(BuildContext context) {
    const int previewGridSize = 4; // Фиксированный размер поля превью

    // Вычисляем смещение для центрирования фигуры в поле 4x4
    final int pieceWidth = piece.shape.isNotEmpty ? piece.shape[0].length : 0;
    final int pieceHeight = piece.shape.length;

    // Смещение для центрирования (округляем вниз)
    final int offsetX = (previewGridSize - pieceWidth) ~/ 2;
    final int offsetY = (previewGridSize - pieceHeight) ~/ 2;

    return SizedBox(
      height: 60, // Размер контейнера для превью
      width: 60,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: previewGridSize, // Фиксированная ширина сетки
        ),
        itemCount: previewGridSize * previewGridSize, // Всего ячеек в сетке 4x4
        itemBuilder: (context, index) {
          int row = index ~/ previewGridSize;
          int col = index % previewGridSize;

          // Проверяем, должна ли эта ячейка в превью быть частью фигуры
          bool isPieceBlock = false;
          int pieceRow = row - offsetY;
          int pieceCol = col - offsetX;

          if (pieceRow >= 0 &&
              pieceRow < pieceHeight &&
              pieceCol >= 0 &&
              pieceCol < pieceWidth &&
              piece.shape[pieceRow][pieceCol] == 1) {
            isPieceBlock = true;
          }

          return Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: isPieceBlock
                  ? piece.color
                  : Colors.grey.shade900
                      .withOpacity(0.1), // Цвет фигуры или прозрачный фон
              borderRadius: BorderRadius.circular(2),
            ),
          );
        },
      ),
    );
  }
}

/// Общий виджет для создания информационного блока с меткой и значением/дочерним виджетом.
Widget buildInfoBox(String label, String value,
    {Widget? child, Color? backgroundColor, Color? borderColor}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: backgroundColor ?? Colors.grey.shade900,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: borderColor ?? Colors.grey.shade800),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        const SizedBox(height: 4),
        child ??
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
      ],
    ),
  );
}
