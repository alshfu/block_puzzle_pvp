import 'package:flutter/material.dart';

class GameControls extends StatelessWidget {
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onRotate;
  final VoidCallback onDown;
  final VoidCallback onHardDrop;

  const GameControls({
    super.key,
    required this.onLeft,
    required this.onRight,
    required this.onRotate,
    required this.onDown,
    required this.onHardDrop,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.grey.shade900.withOpacity(0.8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left and Rotate on the left side
            Row(
              children: [
                _buildControlButton(icon: Icons.arrow_left, onPressed: onLeft),
                const SizedBox(width: 16),
                _buildControlButton(
                    icon: Icons.rotate_right, onPressed: onRotate),
              ],
            ),
            // Hard Drop in the middle
            _buildControlButton(
                icon: Icons.keyboard_double_arrow_down,
                onPressed: onHardDrop,
                isLarge: true),
            // Down and Right on the right side
            Row(
              children: [
                _buildControlButton(
                    icon: Icons.arrow_downward, onPressed: onDown),
                const SizedBox(width: 16),
                _buildControlButton(
                    icon: Icons.arrow_right, onPressed: onRight),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(
      {required IconData icon,
      required VoidCallback onPressed,
      bool isLarge = false}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: EdgeInsets.all(isLarge ? 20 : 15),
        backgroundColor: Colors.grey.shade800,
        foregroundColor: Colors.white,
      ),
      child: Icon(icon, size: isLarge ? 32 : 28),
    );
  }
}
