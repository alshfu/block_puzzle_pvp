// lib/games/tetris/tetris_settings_screen.dart

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'tetris_game_screen.dart';
import 'tetris_game_settings.dart';

class TetrisSettingsScreen extends StatefulWidget {
  const TetrisSettingsScreen({super.key});

  @override
  State<TetrisSettingsScreen> createState() => _TetrisSettingsScreenState();
}

class _TetrisSettingsScreenState extends State<TetrisSettingsScreen> {
  double _startingLevel = 1.0;
  bool _enableGarbageLines = false;
  bool _enableBlockGravity = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.tetris} - ${l10n.settings}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.speed),
              title: Text(l10n.startingLevel),
              subtitle: Text('${l10n.level}: ${_startingLevel.toInt()}'),
            ),
            Slider(
              value: _startingLevel,
              min: 1,
              max: 15,
              divisions: 14,
              label: _startingLevel.toInt().toString(),
              onChanged: (double value) {
                setState(() {
                  _startingLevel = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: Text(l10n.tetrisEnableGarbageLines),
              subtitle: Text(l10n.tetrisEnableGarbageLinesSubtitle),
              value: _enableGarbageLines,
              onChanged: (bool value) {
                setState(() {
                  _enableGarbageLines = value;
                });
              },
              secondary: const Icon(Icons.delete_sweep_outlined),
            ),
            SwitchListTile(
              title: Text(l10n.tetrisEnableBlockGravity),
              subtitle: Text(l10n.tetrisEnableBlockGravitySubtitle),
              value: _enableBlockGravity,
              onChanged: (bool value) {
                setState(() {
                  _enableBlockGravity = value;
                });
              },
              secondary: const Icon(Icons.compress),
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF3498db),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final settings = TetrisGameSettings(
                  startingLevel: _startingLevel.toInt(),
                  enableGarbageLines: _enableGarbageLines,
                  enableBlockGravity: _enableBlockGravity,
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TetrisGameScreen(settings: settings),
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