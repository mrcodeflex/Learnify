import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rounded Duolingo-style progress bar with a soft highlight stripe.
class DuoProgressBar extends StatelessWidget {
  /// 0..1
  final double value;
  final double height;
  final Color color;
  final Color backgroundColor;

  const DuoProgressBar({
    super.key,
    required this.value,
    this.height = 16,
    this.color = AppColors.green,
    this.backgroundColor = AppColors.border,
  });

  @override
  Widget build(BuildContext context) {
    final double v = value.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: backgroundColor,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
                width: constraints.maxWidth * v,
                height: height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                child: v <= 0
                    ? null
                    : Stack(
                        children: <Widget>[
                          Positioned(
                            top: height * 0.2,
                            left: height * 0.4,
                            right: height * 0.4,
                            child: Container(
                              height: height * 0.22,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(height),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
