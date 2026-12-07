import 'dart:math'; // Для Random()

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/player_stats.dart';
import '../services/firebase_service.dart';
import '../widgets/identicon_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _nameController = TextEditingController();
  PlayerStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final stats = await _firebaseService.loadPlayerStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _nameController.text = stats.playerName;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_stats == null || !mounted) return;

    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    setState(() => _isLoading = true);
    _stats!.playerName = newName;

    await _firebaseService.savePlayerProfile(_stats!);

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileSaved)),
      );
      // Перезагружаем профиль, чтобы обновить UI после сохранения
      await _loadProfile();
    }
  }

  void _changeAvatar() {
    if (_stats == null) return;
    setState(() {
      _stats!.avatarId = Random().nextInt(10000); // Генерируем новый случайный ID
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!_isLoading) // Показываем кнопку сохранения только когда данные загружены
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveProfile,
              tooltip: l10n.save,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView( // Добавляем SingleChildScrollView для предотвращения переполнения
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Аватар и имя
            IdenticonAvatar(
              text: _stats!.playerName,
              seed: _stats!.avatarId,
              size: 100,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _changeAvatar,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.chooseAvatar),
            ),
            const SizedBox(height: 24),
            // Поле ввода имени игрока
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.playerName,
                hintText: l10n.enterYourName,
                border: const OutlineInputBorder(),
                suffixIcon: _nameController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _nameController.clear();
                    setState(() {}); // Перестраиваем виджет, чтобы скрыть кнопку очистки
                  },
                )
                    : null,
              ),
              onChanged: (value) {
                setState(() {}); // Перестраиваем виджет, чтобы показать/скрыть кнопку очистки
              },
              onSubmitted: (_) => _saveProfile(), // Сохраняем при отправке
            ),
            const SizedBox(height: 24),
            // Уровень игрока
            _buildStatRow(l10n.playerLevel, '${_stats!.level}'),
            const SizedBox(height: 24),
            // Карточка статистики
            _buildStatsCard(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(AppLocalizations l10n) {
    final playtime = Duration(seconds: _stats!.totalPlaytimeSeconds);
    final playtimeFormatted =
        "${playtime.inHours}h ${playtime.inMinutes.remainder(60)}m";

    return Card(
      color: Theme.of(context).cardColor.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.statistics,
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(height: 24),
            _buildStatRow(l10n.gamesPlayed, '${_stats!.gamesPlayed}'),
            _buildStatRow(l10n.totalPlaytime, playtimeFormatted),

            // Статистика Тетриса
            const Divider(height: 24),
            Text(l10n.tetrisStats,
                style: Theme.of(context).textTheme.titleMedium),
            _buildStatRow(l10n.highScore, '${_stats!.tetrisHighScore}'),
            _buildStatRow(l10n.pvpWins, '${_stats!.tetrisPvpWins}'),

            // Статистика Змейки
            const Divider(height: 24),
            Text(l10n.snakeStats, // Используем новый ключ локализации
                style: Theme.of(context).textTheme.titleMedium),
            _buildStatRow(l10n.highScore, '${_stats!.snakeHighScore}'),
            _buildStatRow(l10n.pvpWins, '${_stats!.snakePvpWins}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}