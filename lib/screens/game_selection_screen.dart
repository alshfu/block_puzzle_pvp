// lib/screens/game_selection_screen.dart
import 'package:flutter/material.dart';

import '../common/enums.dart';
import '../l10n/app_localizations.dart';
import '../models/player_stats.dart';
import '../services/firebase_service.dart';
import '../widgets/game_selection_button.dart';
import 'game_mode_selection_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart'; // ИСПРАВЛЕНИЕ: Добавлен импорт

class GameSelectionScreen extends StatefulWidget {
  const GameSelectionScreen({super.key});

  @override
  State<GameSelectionScreen> createState() => _GameSelectionScreenState();
}

class _GameSelectionScreenState extends State<GameSelectionScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  Future<PlayerStats>? _playerStatsFuture;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    setState(() {
      _playerStatsFuture = _firebaseService.loadPlayerStats();
    });
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen))
        .then((_) => _loadStats()); // Обновляем статистику после возврата
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<PlayerStats>(
          future: _playerStatsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(child: Text('Could not load player data.'));
            }
            final playerStats = snapshot.data!;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(l10n, playerStats),
                  const Spacer(),
                  GameSelectionButton(
                    title: l10n.tetris,
                    color: const Color(0xFF3498db),
                    onTap: () => _navigateTo(GameModeSelectionScreen(
                      gameType: GameType.tetris,
                      playerStats: playerStats,
                    )),
                  ),
                  const SizedBox(height: 20),
                  GameSelectionButton(
                    title: l10n.snake,
                    color: const Color(0xFF9b59b6),
                    onTap: () => _navigateTo(GameModeSelectionScreen(
                      gameType: GameType.snake,
                      playerStats: playerStats,
                    )),
                  ),
                  const Spacer(),
                  _buildFooter(l10n),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, PlayerStats stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.person, color: Colors.white70),
          label: Text(stats.playerName,
              style: const TextStyle(color: Colors.white)),
          onPressed: () => _navigateTo(const ProfileScreen()),
        ),
        TextButton.icon(
          icon: const Icon(Icons.logout, color: Colors.white70),
          label: Text(l10n.logout, style: const TextStyle(color: Colors.white)),
          onPressed: () async {
            await _firebaseService.signOut();
            // AuthGate обработает перенаправление
          },
        ),
      ],
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: const Icon(Icons.leaderboard, size: 30),
          tooltip: l10n.leaderboard,
          onPressed: () => _navigateTo(const LeaderboardScreen()),
        ),
        IconButton(
          icon: const Icon(Icons.settings, size: 30),
          tooltip: l10n.settings,
          onPressed: () => _navigateTo(const SettingsScreen()),
        ),
      ],
    );
  }
}