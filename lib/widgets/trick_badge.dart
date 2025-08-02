import 'package:flutter/material.dart';
import 'package:puppy_time/models/puppy_state.dart';

class TrickBadge extends StatelessWidget {
  final TrickType trick;
  final bool isMastered;
  final VoidCallback? onTap;

  const TrickBadge({
    super.key,
    required this.trick,
    required this.isMastered,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(
                _getTrickIcon(trick),
                size: 32,
                color: isMastered ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 8),
              Text(
                trick.displayName,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              if (isMastered)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTrickIcon(TrickType trick) {
    switch (trick) {
      case TrickType.spin:
        return Icons.rotate_right;
      case TrickType.highFive:
        return Icons.pan_tool;
      case TrickType.roll:
        return Icons.flip;
      case TrickType.jump:
        return Icons.keyboard_arrow_up;
      case TrickType.dance:
        return Icons.music_note;
      case TrickType.bow:
        return Icons.keyboard_arrow_down;
    }
  }
} 