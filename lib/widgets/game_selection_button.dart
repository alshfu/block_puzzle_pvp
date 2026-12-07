import 'package:flutter/material.dart';

class GameSelectionButton extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  final String? recordTitle;
  final int? recordValue;

  const GameSelectionButton({
    super.key,
    required this.title,
    this.subtitle,
    required this.color,
    required this.onTap,
    this.recordTitle,
    this.recordValue,
  });

  @override
  Widget build(BuildContext context) {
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
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                style: const TextStyle(fontSize: 14, color: Colors.white70)),
          ],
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
