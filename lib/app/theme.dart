import 'package:material_ui/material_ui.dart';

/// Palette from UI-SPEC §1.
abstract final class AppColors {
  static const primary = Color(0xFF639F86);
  static const primaryDark = Color(0xFF386A55);
  static const accentText = Color(0xFF268960);
  static const secondary = Color(0xFFFDC229);
  static const background = Color(0xFFFAFAF5);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF40402E);
  static const textSecondary = Color(0xFF8F8C85);
  static const error = Color(0xFFF4511E);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.background,
    error: AppColors.error,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.secondary,
      foregroundColor: Colors.black,
      shape: CircleBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.text,
        minimumSize: const Size(220, 56),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 18),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accentText, textStyle: const TextStyle(fontSize: 17)),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.card,
      elevation: 1,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    textTheme: const TextTheme(bodyMedium: TextStyle(color: AppColors.text)),
  );
}
