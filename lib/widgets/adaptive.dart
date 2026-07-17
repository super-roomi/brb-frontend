import 'package:flutter/material.dart';

/// Material 3 window-size breakpoints (logical px).
abstract final class Breakpoints {
  /// ≥ 600: tablet portrait / landscape phone — "medium" window.
  static const double medium = 600;

  /// ≥ 840: tablet landscape / desktop — "expanded" window.
  static const double expanded = 840;
}

/// Centers [child] and caps its width, so full-bleed phone layouts don't
/// stretch edge-to-edge on tablets. On phones the incoming constraint is
/// already tighter than [maxWidth], so this is layout-neutral and costs
/// nothing — no MediaQuery dependency, purely constraint-driven.
class ContentWidth extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const ContentWidth({super.key, this.maxWidth = 680, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
