import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BottomTab {
  const BottomTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class CustomBottomNav extends StatefulWidget {
  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.tabs,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final List<BottomTab> tabs;

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav>
    with TickerProviderStateMixin {
  late List<AnimationController> _iconControllers;

  @override
  void initState() {
    super.initState();
    _iconControllers = List.generate(
      widget.tabs.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 220),
        upperBound: 0.12,
      ),
    );
    _syncIconAnimations();
  }

  @override
  void didUpdateWidget(covariant CustomBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _syncIconAnimations();
    }
    if (oldWidget.tabs.length != widget.tabs.length) {
      for (final c in _iconControllers) {
        c.dispose();
      }
      _iconControllers = List.generate(
        widget.tabs.length,
        (i) => AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
          upperBound: 0.12,
        ),
      );
      _syncIconAnimations();
    }
  }

  void _syncIconAnimations() {
    for (var i = 0; i < _iconControllers.length; i++) {
      if (i == widget.currentIndex) {
        _iconControllers[i].forward();
      } else {
        _iconControllers[i].reverse();
      }
    }
  }

  @override
  void dispose() {
    for (final c in _iconControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                colors: [
                  scheme.surface.withValues(alpha: isDark ? 0.45 : 0.62),
                  scheme.surface.withValues(alpha: isDark ? 0.28 : 0.45),
                ],
              ),
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final tabCount = widget.tabs.length;
                  final tabWidth = width / tabCount;
                  final indicatorWidth = (tabWidth * 0.72).clamp(52.0, 92.0);
                  final left = tabWidth * widget.currentIndex +
                      (tabWidth - indicatorWidth) / 2;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        left: left,
                        width: indicatorWidth,
                        top: 6,
                        bottom: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: scheme.surface.withValues(alpha: 0.55),
                            border: Border.all(
                              color: scheme.outline.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(tabCount, (index) {
                          final selected = index == widget.currentIndex;
                          return Expanded(
                            child: _NavItem(
                              tab: widget.tabs[index],
                              selected: selected,
                              scaleAnimation: _iconControllers[index],
                              onTap: () {
                                if (index == widget.currentIndex) return;
                                HapticFeedback.lightImpact();
                                widget.onChanged(index);
                              },
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.scaleAnimation,
    required this.onTap,
  });

  final BottomTab tab;
  final bool selected;
  final AnimationController scaleAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: scaleAnimation,
              builder: (context, child) {
                final scale = 1.0 + scaleAnimation.value;
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Icon(
                tab.icon,
                size: 24,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    letterSpacing: 0.1,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
