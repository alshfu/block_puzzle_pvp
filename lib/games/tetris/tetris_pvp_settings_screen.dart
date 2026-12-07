// lib/games/tetris/tetris_pvp_settings_screen.dart

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'tetris_game_settings.dart';
import 'tetris_pvp_screen.dart';

class TetrisPvpSettingsScreen extends StatefulWidget {
  const TetrisPvpSettingsScreen({super.key});

  @override
  State<TetrisPvpSettingsScreen> createState() =>
      _TetrisPvpSettingsScreenState();
}

class _TetrisPvpSettingsScreenState extends State<TetrisPvpSettingsScreen> {
  double _startingLevel = 1.0;
  // --- НОВОЕ: Состояния для новых настроек ---
  bool _enableGarbageLines = false;
  bool _enableBlockGravity = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.pvpVsBot} - ${l10n.settings}'),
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
            // --- НОВОЕ: Переключатели для новых механик ---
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
                backgroundColor: const Color(0xFFe74c3c), // PvP color
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                // --- ИЗМЕНЕНО: Передаем все настройки ---
                final settings = TetrisGameSettings(
                  startingLevel: _startingLevel.toInt(),
                  enableGarbageLines: _enableGarbageLines,
                  enableBlockGravity: _enableBlockGravity,
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TetrisPvpScreen(settings: settings),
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