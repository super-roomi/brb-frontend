import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// One destination in [AppBottomNav].
class AppBottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// Shows the golden dot on this item (e.g. an unseen booking update).
  final bool showDot;

  const AppBottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.showDot = false,
  });
}

/// Custom bottom navigation bar for the Heritage & Edge design system. Built by
/// hand instead of Material's [BottomNavigationBar] so we can: drop the ink
/// ripple, scale up + gild the selected item, and hang a golden dot off a
/// destination. Purely presentational — selection state lives in the parent.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppBottomNavItem> items;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    // Lift the bar clear of the Android nav controls / iOS home indicator, then
    // add a little extra breathing room above them.
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Palette.paper,
        // Soft top shadow: a gentle separation from scrolling content behind
        // the bar, deliberately faint so it doesn't read as a hard line.
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(top: 8, bottom: safeBottom + 10),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              _NavItem(
                item: items[i],
                selected: i == currentIndex,
                onTap: () {
          HapticFeedback.selectionClick();
          onTap(i);
        },
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final AppBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Selected items glow the app's signature gold; the rest stay faint ink.
    final color = selected ? Palette.gold : Palette.inkFaint;
    final labelStyle = Theme.of(context).textTheme.labelSmall!.copyWith(
          color: color,
          letterSpacing: 0.2,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );

    return Expanded(
      // opaque so the whole cell is tappable, and GestureDetector (not InkWell)
      // so there's no spreading ripple on tap.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Tween the icon colour so it eases into gold alongside the
                  // scale/label rather than snapping.
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: const Duration(milliseconds: 220),
                    builder: (context, animatedColor, _) => Icon(
                      selected ? item.activeIcon : item.icon,
                      color: animatedColor,
                      size: 26,
                    ),
                  ),
                  if (item.showDot)
                    PositionedDirectional(
                      end: -4,
                      top: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: Palette.gold,
                          shape: BoxShape.circle,
                          // Ring in the bar colour so the dot reads cleanly
                          // against the icon behind it.
                          border: Border.all(color: Palette.paper, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: labelStyle,
                child: Text(item.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
