import 'package:flutter/material.dart';

/// Subtle premium backdrop — no loud blobs.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.emergencyRed = false,
  });

  final Widget child;
  final bool emergencyRed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final colors = emergencyRed
        ? (isDark
            ? [
                scheme.errorContainer.withValues(alpha: 0.35),
                scheme.surface,
              ]
            : [
                scheme.errorContainer.withValues(alpha: 0.45),
                scheme.surface,
              ])
        : (isDark
            ? [
                Color(0xFF1A1816),
                scheme.surface,
              ]
            : [
                Color(0xFFF0EFED),
                scheme.surface,
              ]);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: child,
    );
  }
}
