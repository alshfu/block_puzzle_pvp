import 'package:flutter/material.dart';

import '../../../common/enums.dart'; // ADDED
import '../../../l10n/app_localizations.dart';
import '../game_logic/piece.dart';
// REMOVED: import '../game_logic/pvp_board.dart';
import 'common_info_widgets.dart';

class PvpInfoPanel extends StatelessWidget {
  final int score;
  final PlayerType currentPlayer;
  final Piece humanNextPiece;
  final Piece botNextPiece;
  final bool isPaused;
  final VoidCallback onPauseToggle;

  const PvpInfoPanel({
    super.key,
    required this.score,
    required this.currentPlayer,
    required this.humanNextPiece,
    required this.botNextPiece,
    required this.isPaused,
    required this.onPauseToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.black.withOpacity(0.2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildInfoBox(l10n.score, score.toString(),
              borderColor: Colors.grey.shade800),
          const SizedBox(height: 20),
          _buildTurnIndicator(),
          const SizedBox(height: 20),
          _buildNextPieceBox('СЛЕДУЮЩАЯ (ВЫ)', humanNextPiece),
          const SizedBox(height: 16),
          _buildNextPieceBox('СЛЕДУЮЩАЯ (БОТ)', botNextPiece),
          const SizedBox(height: 24),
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
        ],
      ),
    );
  }

  Widget _buildTurnIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          currentPlayer == PlayerType.human ? 'ВАШ ХОД' : 'ХОД БОТА',
          // TODO: Localize
          style: TextStyle(
            color: currentPlayer == PlayerType.human
                ? Colors.greenAccent
                : Colors.redAccent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildNextPieceBox(String label, Piece piece) {
    return buildInfoBox(
      label,
      '',
      child: Center(
        child: SizedBox(
          height: 60,
          width: 60,
          child: NextPiecePreview(piece: piece),
        ),
      ),
      borderColor: Colors.grey.shade800,
    );
  }
}
