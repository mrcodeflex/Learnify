import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Heart icon with the number of hearts left (grey when empty).
class HeartWidget extends StatelessWidget {
  final int hearts;

  const HeartWidget({super.key, required this.hearts});

  @override
  Widget build(BuildContext context) {
    final bool alive = hearts > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.favorite_rounded,
          color: alive ? AppColors.red : AppColors.lockedGreyDark,
          size: 26,
        ),
        const SizedBox(width: 4),
        Text(
          '$hearts',
          style: TextStyle(
            color: alive ? AppColors.red : AppColors.lockedGreyDark,
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
      ],
    );
  }
}

/// Small icon + number chip used for XP and streak in the top bars.
class StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const StatChip({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, color: color, size: 26),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ],
    );
  }
}
