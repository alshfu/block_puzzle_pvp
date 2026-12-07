// lib/screens/game_mode_selection_screen.dart

import 'package:flutter/material.dart';

import '../common/enums.dart';
import '../games/snake/snake_multi_chaos_settings_screen.dart'; // ИМПОРТ НОВОГО ЭКРАНА
import '../games/snake/snake_pvp_settings_screen.dart';
import '../games/snake/snake_settings_screen.dart';
import '../games/tetris/tetris_network_settings_screen.dart';
import '../games/tetris/tetris_pvp_settings_screen.dart';
import '../games/tetris/tetris_settings_screen.dart';
import '../l10n/app_localizations.dart';
import '../models/player_stats.dart';
import 'matchmaking_screen.dart';

class GameModeSelectionScreen extends StatelessWidget {
  final GameType gameType;
  final PlayerStats playerStats;

  const GameModeSelectionScreen({
    super.key,
    required this.gameType,
    required this.playerStats,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String screenTitle = '';
    List<Widget> modeButtons = [];

    switch (gameType) {
      case GameType.tetris:
        screenTitle = l10n.tetris;
        modeButtons = [
          _buildModeButton(
            l10n: l10n,
            title: l10n.classic,
            subtitle: l10n.classicMode,
            color: const Color(0xFF3498db),
            recordTitle: l10n.highScore,
            recordValue: playerStats.tetrisHighScore,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const TetrisSettingsScreen())),
          ),
          const SizedBox(height: 20),
          _buildModeButton(
            l10n: l10n,
            title: "PvP",
            subtitle: l10n.pvpVsBot,
            color: const Color(0xFFe74c3c),
            recordTitle: l10n.wins,
            recordValue: playerStats.tetrisPvpWins,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const TetrisPvpSettingsScreen())),
          ),
          const SizedBox(height: 20),
          _buildModeButton(
            l10n: l10n,
            title: l10n.pvpOnline,
            subtitle: l10n.pvpOnlineSubtitle,
            color: const Color(0xFFf1c40f),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TetrisNetworkSettingsScreen(),
                ),
              );
            },
          ),
        ];
        break;

      case GameType.snake:
        screenTitle = l10n.snake;
        modeButtons = [
          _buildModeButton(
            l10n: l10n,
            title: l10n.classic,
            subtitle: l10n.classicMode,
            color: const Color(0xFF9b59b6),
            recordTitle: l10n.highScore,
            recordValue: playerStats.snakeHighScore,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const SnakeSettingsScreen())),
          ),
          const SizedBox(height: 20),
          _buildModeButton(
            l10n: l10n,
            title: "PvP",
            subtitle: l10n.pvpVsBot,
            color: const Color(0xFFe67e22),
            recordTitle: l10n.wins,
            recordValue: playerStats.snakePvpWins,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const SnakePvpSettingsScreen())),
          ),
          const SizedBox(height: 20),
          _buildModeButton(
            l10n: l10n,
            title: l10n.pvpOnline,
            subtitle: l10n.pvpOnlineSubtitle,
            color: const Color(0xFF1abc9c),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MatchmakingScreen(gameType: gameType),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          // --- НОВАЯ КНОПКА ДЛЯ РЕЖИМА "МУЛЬТИ-ЗМЕЙКА ХАОС" ---
          _buildModeButton(
            l10n: l10n,
            title: l10n.multiSnakeChaos,
            subtitle: l10n.multiSnakeChaosSubtitle,
            color: const Color(0xFF8e44ad), // Новый цвет для режима
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SnakeMultiChaosSettingsScreen(),
                ),
              );
            },
          ),
        ];
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(screenTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: modeButtons,
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required AppLocalizations l10n,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    String? recordTitle,
    int? recordValue,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      onPressed: onTap,
      child: Column(
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(fontSize: 14, color: Colors.white70)),
          if (recordTitle != null && recordValue != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                '$recordTitle: $recordValue',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ),
        ],
      ),
    );
  }
}