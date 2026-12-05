import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Big rounded Duolingo-style button with a flat "depth" shadow.
/// Pass `onPressed: null` to show the disabled (grey) look.
class DuoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color depthColor;
  final Color textColor;
  final IconData? icon;

  const DuoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.green,
    this.depthColor = AppColors.greenDark,
    this.textColor = Colors.white,
    this.icon,
  });

  /// White button with a grey outline (secondary action).
  const DuoButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  })  : color = Colors.white,
        depthColor = AppColors.border,
        textColor = AppColors.blue;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Color face = enabled ? color : AppColors.border;
    final Color depth = enabled ? depthColor : AppColors.lockedGreyDark;
    final Color foreground = enabled ? textColor : AppColors.textLight;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: double.infinity,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(16),
            border: color == Colors.white ? Border.all(color: AppColors.border, width: 2) : null,
            boxShadow: <BoxShadow>[BoxShadow(color: depth, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, color: foreground, size: 22),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
