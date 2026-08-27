import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:barber_mobile/l10n/app_localizations.dart';
import 'package:barber_mobile/screens/onboarding_carousel.dart';
import 'package:barber_mobile/screens/onboarding_tours.dart';
import 'package:barber_mobile/state/onboarding.dart';

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('ckb')],
      home: child,
    );

void main() {
  test('customer and barber tours use separate flag keys', () {
    // A barber is also a customer account; one tour must not suppress the other.
    expect(OnboardingFlags.customerKey, isNot(OnboardingFlags.barberKey));
  });

  test('flag keys are versioned so a future release can re-show the tour', () {
    expect(OnboardingFlags.customerKey, endsWith('_v1'));
    expect(OnboardingFlags.barberKey, endsWith('_v1'));
  });

  testWidgets('customer tour has 4 slides, barber tour 3', (tester) async {
    late AppLocalizations l;
    await tester.pumpWidget(_host(Builder(builder: (context) {
      l = AppLocalizations.of(context);
      return const SizedBox.shrink();
    })));
    expect(customerSlides(l), hasLength(4));
    expect(barberSlides(l), hasLength(3));
    // Every slide carries real copy — a blank title/body would ship silently.
    for (final s in [...customerSlides(l), ...barberSlides(l)]) {
      expect(s.title.trim(), isNotEmpty);
      expect(s.body.trim(), isNotEmpty);
    }
  });

  testWidgets('carousel advances and shows the finish label on the last slide',
      (tester) async {
    late AppLocalizations l;
    await tester.pumpWidget(_host(Builder(builder: (context) {
      l = AppLocalizations.of(context);
      return OnboardingCarousel(slides: barberSlides(context.l));
    })));
    await tester.pumpAndSettle();

    // Starts on slide 1 with "Next", not the finish label.
    expect(find.text(l.onboardingNext), findsOneWidget);
    expect(find.text(l.onboardingStart), findsNothing);

    // Advance to the last slide (3 slides = 2 taps).
    await tester.tap(find.text(l.onboardingNext));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.onboardingNext));
    await tester.pumpAndSettle();

    expect(find.text(l.onboardingStart), findsOneWidget);
    // Skip stays available throughout.
    expect(find.text(l.onboardingSkip), findsOneWidget);
  });
}

extension on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}
