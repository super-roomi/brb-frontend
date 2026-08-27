import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/onboarding.dart';
import 'onboarding_carousel.dart';

/// Slide content for the two tours, plus the one-time gate that shows them.
///
/// Content lives here rather than in the carousel so the carousel stays a dumb
/// renderer, and so both tours are described in one place.

List<OnboardingSlide> customerSlides(AppLocalizations l) => [
      OnboardingSlide(
        icon: Icons.travel_explore,
        title: l.obCustomer1Title,
        body: l.obCustomer1Body,
      ),
      OnboardingSlide(
        icon: Icons.event_available,
        title: l.obCustomer2Title,
        body: l.obCustomer2Body,
      ),
      OnboardingSlide(
        icon: Icons.group,
        title: l.obCustomer3Title,
        body: l.obCustomer3Body,
      ),
      OnboardingSlide(
        icon: Icons.notifications_active,
        title: l.obCustomer4Title,
        body: l.obCustomer4Body,
      ),
    ];

List<OnboardingSlide> barberSlides(AppLocalizations l) => [
      OnboardingSlide(
        icon: Icons.inbox,
        title: l.obBarber1Title,
        body: l.obBarber1Body,
      ),
      OnboardingSlide(
        icon: Icons.today,
        title: l.obBarber2Title,
        body: l.obBarber2Body,
      ),
      OnboardingSlide(
        icon: Icons.insights,
        title: l.obBarber3Title,
        body: l.obBarber3Body,
      ),
    ];

/// Show the tour once, then never again for that key.
///
/// Call from a screen's initState. Waits for the first frame so the tour is
/// pushed over a laid-out app rather than competing with the first paint, and
/// re-checks `mounted` after every await — the user can leave (or be signed
/// out) while the flag read is in flight.
Future<void> maybeShowTour({
  required BuildContext context,
  required String flagKey,
  required List<OnboardingSlide> Function(AppLocalizations) slides,
}) async {
  if (!await OnboardingFlags.instance.shouldShow(flagKey)) return;
  if (!context.mounted) return;

  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;

  await Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) =>
          OnboardingCarousel(slides: slides(AppLocalizations.of(context))),
    ),
  );
  // Marked seen on ANY exit — finished, skipped, or swiped/back-dismissed.
  // Anything else risks showing it again to someone who deliberately left.
  await OnboardingFlags.instance.markSeen(flagKey);
}
