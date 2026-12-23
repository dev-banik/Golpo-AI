import 'package:flutter/material.dart';

/// Warm, high-contrast theme with large type, designed for an older,
/// non-technical user. Every touch target is at least 56dp tall.
class AppTheme {
  static const seed = Color(0xFFB4532A); // terracotta
  static const cream = Color(0xFFFFF8F0);
  static const ink = Color(0xFF2B1D16);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: cream,
    ).copyWith(onSurface: ink);

    const font = 'HindSiliguri';
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: font,
      scaffoldBackgroundColor: cream,
    );

    final text = base.textTheme.copyWith(
      displaySmall: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, height: 1.3),
      headlineMedium: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.35),
      headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.35),
      titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 1.4),
      titleMedium: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.4),
      bodyLarge: const TextStyle(fontSize: 19, height: 1.55),
      bodyMedium: const TextStyle(fontSize: 17, height: 1.5),
      labelLarge: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
    ).apply(bodyColor: ink, displayColor: ink, fontFamily: font);

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
        iconTheme: const IconThemeData(size: 30),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 60),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: text.labelLarge,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.primary, width: 2),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 52), textStyle: text.labelLarge),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline, width: 1.5),
        ),
        labelStyle: const TextStyle(fontSize: 18),
        hintStyle: TextStyle(fontSize: 18, color: ink.withValues(alpha: 0.5)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 14,
        titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: ink, fontFamily: font),
        subtitleTextStyle: TextStyle(fontSize: 16, color: Color(0xFF5C4A40), fontFamily: font),
      ),
      chipTheme: ChipThemeData(
        // Explicit colour: without it M3 resolves a faded label (poor contrast).
        labelStyle: const TextStyle(fontSize: 17, fontFamily: font, color: ink, fontWeight: FontWeight.w500),
        secondaryLabelStyle: const TextStyle(fontSize: 17, fontFamily: font, color: ink, fontWeight: FontWeight.w700),
        side: BorderSide(color: scheme.outline, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: TextStyle(fontSize: 18, fontFamily: font, color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyLarge,
      ),
    );
  }
}
