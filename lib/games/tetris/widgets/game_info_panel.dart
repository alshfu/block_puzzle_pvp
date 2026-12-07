import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../game_logic/piece.dart';
import 'common_info_widgets.dart'; // Импортируем новые общие виджеты

class GameInfoPanel extends StatelessWidget {
  final int score;
  final int level;
  final Piece nextPiece;
  final bool isPaused;
  final VoidCallback onPauseToggle;
  final VoidCallback onRestart;

  const GameInfoPanel({
    super.key,
    required this.score,
    required this.level,
    required this.nextPiece,
    required this.isPaused,
    required this.onPauseToggle,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildInfoBox(l10n.score, score.toString()),
          // Используем общий buildInfoBox
          const SizedBox(height: 16),
          buildInfoBox(l10n.level, level.toString()),
          // Используем общий buildInfoBox
          const SizedBox(height: 16),
          buildInfoBox(l10n.next, '',
              child: NextPiecePreview(piece: nextPiece)),
          // Используем общий buildInfoBox и NextPiecePreview
          const SizedBox(height: 24),
          // Кнопка Паузы/Продолжить
          ElevatedButton.icon(
            onPressed: onPauseToggle,
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            label: Text(isPaused ? l10n.resume : l10n.pause),
            style: ElevatedButton.styleFrom(
              backgroundColor: isPaused ? Colors.green : Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const Spacer(),
          // Кнопка "Заново" остается внизу
          OutlinedButton.icon(
            onPressed: onRestart,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.restart),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}
