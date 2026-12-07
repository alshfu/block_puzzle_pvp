// lib/games/snake/snake_pvp_settings_screen.dart

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../snake/snake_game_settings.dart';
import '../snake/snake_pvp_game_screen.dart';

class SnakePvpSettingsScreen extends StatefulWidget {
  const SnakePvpSettingsScreen({super.key});

  @override
  State<SnakePvpSettingsScreen> createState() => _SnakePvpSettingsScreenState();
}

class _SnakePvpSettingsScreenState extends State<SnakePvpSettingsScreen> {
  bool _isBorderless = false;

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
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFFe67e22),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final settings = SnakeGameSettings(
                  isBorderless: _isBorderless,
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SnakePvpGameScreen(settings: settings),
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