import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/locale_controller.dart';
import '../theme.dart';

/// The app-wide language selector, shared by the login screen and the profile
/// page. Writing through [LocaleController] persists the choice to secure
/// storage and rebuilds MaterialApp, so a selection made on login carries
/// through onboarding and the rest of the app — and stays changeable later.
///
/// Styled to the Heritage & Edge system: the selected language reads as a solid
/// charcoal chip, the rest as quiet outlined chips. Gold stays reserved for
/// booking/confirmation actions, so it is deliberately not used here.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, this.alignment = WrapAlignment.start});

  /// How the row of chips is aligned — centered on login, start-aligned in the
  /// left-aligned settings list.
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = context.watch<LocaleController>().locale?.languageCode ??
        Localizations.localeOf(context).languageCode;

    final options = <(String, String)>[
      ('en', l.languageEnglish),
      ('ar', l.languageArabic),
      ('ckb', l.languageKurdish),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: alignment,
      children: [
        for (final (code, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: current == code,
            showCheckmark: false,
            selectedColor: Palette.charcoal,
            backgroundColor: Palette.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(
                color: current == code ? Palette.charcoal : Palette.border,
              ),
            ),
            labelStyle: TextStyle(
              color: current == code ? Colors.white : Palette.ink,
              fontWeight: current == code ? FontWeight.w600 : FontWeight.w500,
            ),
            onSelected: (_) {
              HapticFeedback.selectionClick();
              context.read<LocaleController>().setLocale(Locale(code));
            },
          ),
      ],
    );
  }
}
