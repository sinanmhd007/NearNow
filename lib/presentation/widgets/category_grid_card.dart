import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';

/// Glass tile with muted premium tones (stone / ink).
class CategoryGridCard extends StatefulWidget {
  const CategoryGridCard({
    super.key,
    required this.category,
    required this.onTap,
    this.heroTag,
  });

  final EmergencyCategory category;
  final VoidCallback onTap;
  final Object? heroTag;

  @override
  State<CategoryGridCard> createState() => _CategoryGridCardState();
}

class _CategoryGridCardState extends State<CategoryGridCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1;
  late final AnimationController _ripple;

  @override
  void initState() {
    super.initState();
    _ripple = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final icon = Hero(
      tag: widget.heroTag ?? 'category_${widget.category.name}',
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surface.withValues(alpha: isDark ? 0.45 : 0.85),
              border: Border.all(
                color: scheme.outline.withValues(alpha: 0.55),
              ),
            ),
            child: Icon(
              widget.category.icon,
              size: 28,
              color: scheme.primary,
            ),
          ),
        ),
      ),
    );

    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            _ripple.forward(from: 0);
            widget.onTap();
          },
          onTapDown: (_) => setState(() => _scale = 0.96),
          onTapCancel: () => setState(() => _scale = 1),
          onTapUp: (_) => setState(() => _scale = 1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: const SizedBox.expand(),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: scheme.surface.withValues(alpha: isDark ? 0.32 : 0.68),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: scheme.outline.withValues(alpha: isDark ? 0.4 : 0.55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      icon,
                      const Spacer(),
                      Text(
                        widget.category.label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.25,
                              color: scheme.onSurface,
                            ),
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _ripple,
                    builder: (context, child) {
                      return IgnorePointer(
                        child: CustomPaint(
                          painter: _RipplePainter(
                            progress: _ripple.value,
                            color: scheme.onSurface.withValues(alpha: 0.12),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(22));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * (1 - progress);
    canvas.drawRRect(rrect.deflate(8 * progress), paint);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
