import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Heritage & Edge — minimalist high-contrast design system.
/// Off-white paper canvas, deep charcoal ink, aged gold reserved for
/// booking/confirmation actions.
abstract final class Palette {
  static const charcoal = Color(0xFF1A1A1B);
  static const charcoalSoft = Color(0xFF303031);
  static const paper = Color(0xFFFAFAFA);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFEAEAEA);
  static const borderStrong = Color(0xFFC7C6CA);
  static const ink = Color(0xFF1B1C1C);
  static const inkSoft = Color(0xFF46474A);
  static const inkFaint = Color(0xFF76777B);
  static const gold = Color(0xFFC5A059);
  static const goldDark = Color(0xFF775A19);
  static const goldSoft = Color(0xFFFED488);
  static const error = Color(0xFFBA1A1A);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: Palette.charcoal,
      onPrimary: Colors.white,
      secondary: Palette.gold,
      onSecondary: Palette.charcoal,
      surface: Palette.paper,
      onSurface: Palette.ink,
      error: Palette.error,
      outline: Palette.borderStrong,
    ),
    scaffoldBackgroundColor: Palette.paper,
  );

  final headlineFont = GoogleFonts.ibmPlexSans;
  final bodyFont = GoogleFonts.notoSans;

  return base.copyWith(
    textTheme: base.textTheme
        .copyWith(
          displaySmall: headlineFont(fontSize: 34, fontWeight: FontWeight.w600, height: 1.15, letterSpacing: -0.5, color: Palette.ink),
          headlineMedium: headlineFont(fontSize: 26, fontWeight: FontWeight.w600, height: 1.25, color: Palette.ink),
          headlineSmall: headlineFont(fontSize: 22, fontWeight: FontWeight.w600, color: Palette.ink),
          titleLarge: headlineFont(fontSize: 19, fontWeight: FontWeight.w600, color: Palette.ink),
          titleMedium: headlineFont(fontSize: 16, fontWeight: FontWeight.w600, color: Palette.ink),
          bodyLarge: bodyFont(fontSize: 16, height: 1.5, color: Palette.ink),
          bodyMedium: bodyFont(fontSize: 14, height: 1.5, color: Palette.inkSoft),
          bodySmall: bodyFont(fontSize: 12, height: 1.35, color: Palette.inkFaint),
          labelLarge: headlineFont(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.8),
          labelSmall: headlineFont(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: Palette.inkFaint),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: headlineFont(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.0,
        color: Palette.ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.charcoal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: headlineFont(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.2),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ink,
        side: const BorderSide(color: Palette.borderStrong),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: headlineFont(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.8),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Palette.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Palette.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Palette.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Palette.charcoal, width: 2),
      ),
      labelStyle: bodyFont(color: Palette.inkFaint),
      hintStyle: bodyFont(color: Palette.inkFaint),
    ),
    cardTheme: const CardThemeData(
      color: Palette.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        side: BorderSide(color: Palette.border),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Palette.paper,
      selectedColor: Palette.charcoal,
      side: const BorderSide(color: Palette.borderStrong),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: headlineFont(fontSize: 13, fontWeight: FontWeight.w500, color: Palette.ink),
      secondaryLabelStyle: headlineFont(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
      showCheckmark: false,
    ),
    dividerTheme: const DividerThemeData(color: Palette.border, thickness: 1, space: 1),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Palette.paper,
      selectedItemColor: Palette.ink,
      unselectedItemColor: Palette.inkFaint,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.charcoal,
      contentTextStyle: bodyFont(color: Colors.white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Palette.charcoal),
    tabBarTheme: TabBarThemeData(
      labelColor: Palette.ink,
      unselectedLabelColor: Palette.inkFaint,
      indicatorColor: Palette.gold,
      labelStyle: headlineFont(fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle: headlineFont(fontSize: 14, fontWeight: FontWeight.w500),
    ),
  );
}

extension SnackBarContext on BuildContext {
  /// Standard transient error toast — one place for the app's error-snackbar
  /// look. Callers already null-check `mounted` before using this.
  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }
}
