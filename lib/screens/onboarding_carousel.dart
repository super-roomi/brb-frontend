import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';

/// One slide of a tour: an icon, a headline, and a single supporting line.
class OnboardingSlide {
  final IconData icon;
  final String title;
  final String body;

  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.body,
  });
}

/// The one-time app tour, shared by the customer and barber flows.
///
/// Deliberately a plain swipeable carousel rather than spotlight coach-marks
/// over live widgets: it needs no GlobalKeys on real screens, cannot break when
/// a layout changes, and mirrors cleanly for RTL (ar/ckb) — the app ships in
/// three languages, two of them right-to-left.
///
/// Pushed full-screen; pops itself when finished or skipped. The caller owns
/// persisting "seen" so this widget stays free of storage concerns.
class OnboardingCarousel extends StatefulWidget {
  final List<OnboardingSlide> slides;

  const OnboardingCarousel({super.key, required this.slides});

  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == widget.slides.length - 1;

  void _next() {
    HapticFeedback.selectionClick();
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _finish() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Palette.charcoal,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                style: TextButton.styleFrom(foregroundColor: Palette.goldSoft),
                child: Text(l.onboardingSkip),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final slide = widget.slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Palette.charcoalSoft,
                            shape: BoxShape.circle,
                            border: Border.all(color: Palette.gold, width: 2),
                          ),
                          child: Icon(slide.icon, size: 54, color: Palette.gold),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: text.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(color: Palette.goldSoft),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? Palette.gold : Palette.charcoalSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 28, 32, 20),
              child: FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                  backgroundColor: Palette.gold,
                  foregroundColor: Palette.charcoal,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(_isLast ? l.onboardingStart : l.onboardingNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
