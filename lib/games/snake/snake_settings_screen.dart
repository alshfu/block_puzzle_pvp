// lib/games/snake/snake_settings_screen.dart

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'snake_game_screen.dart';
import 'snake_game_settings.dart';

class SnakeSettingsScreen extends StatefulWidget {
  const SnakeSettingsScreen({super.key});

  @override
  State<SnakeSettingsScreen> createState() => _SnakeSettingsScreenState();
}

class _SnakeSettingsScreenState extends State<SnakeSettingsScreen> {
  // Local state for the settings on this screen
  bool _isBorderless = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.snake} - ${l10n.settings}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Toggle for "borderless" mode
            SwitchListTile(
              title: Text(l10n.snakeBorderlessField),
              subtitle: Text(l10n.snakeBorderlessFieldSubtitle),
              value: _isBorderless,
              onChanged: (bool value) {
                setState(() {
                  _isBorderless = value;
                });
              },
              secondary: const Icon(Icons.all_out_sharp),
            ),

            const Spacer(), // Takes up all available space

            // "Start Game" button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50), // Stretch to full width
                backgroundColor: const Color(0xFF9b59b6),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                // 1. Create a settings object based on user's choice
                final settings = SnakeGameSettings(
                  isBorderless: _isBorderless,
                );

                // 2. Navigate to the game screen, passing the settings
                Navigator.pushReplacement( // Use pushReplacement so the user can't go back to settings
                  context,
                  MaterialPageRoute(
                    builder: (context) => SnakeGameScreen(settings: settings),
                  ),
                );
              },
              child: Text(
                l10n.startGame,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}