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

  /// Text on [secondary] (yellow) surfaces, the same in both themes.
  static const onSecondary = Color(0xFF40402E);
}

/// Colours that differ between the light and the dark theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.text,
    required this.textSecondary,
    required this.background,
    required this.card,
    required this.accentText,
    required this.rowCard,
    required this.warnCard,
  });

  final Color text, textSecondary, background, card, accentText;

  /// Grouped rows (transaction days) and warning cards.
  final Color rowCard, warnCard;

  static const light = AppPalette(
    text: AppColors.text,
    textSecondary: AppColors.textSecondary,
    background: AppColors.background,
    card: AppColors.card,
    accentText: AppColors.accentText,
    rowCard: Color(0xFFF3F5F3),
    warnCard: Color(0xFFFFEBE5),
  );

  static const dark = AppPalette(
    text: Color(0xFFE9E7DF),
    textSecondary: Color(0xFFA6A39B),
    background: Color(0xFF1C1D1A),
    card: Color(0xFF292A25),
    accentText: Color(0xFF6CC79D),
    rowCard: Color(0xFF30312B),
    warnCard: Color(0xFF4A2A22),
  );

  static AppPalette of(BuildContext context) => Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith(
          {Color? text, Color? textSecondary, Color? background, Color? card, Color? accentText, Color? rowCard, Color? warnCard}) =>
      AppPalette(
        text: text ?? this.text,
        textSecondary: textSecondary ?? this.textSecondary,
        background: background ?? this.background,
        card: card ?? this.card,
        accentText: accentText ?? this.accentText,
        rowCard: rowCard ?? this.rowCard,
        warnCard: warnCard ?? this.warnCard,
      );

  @override
  AppPalette lerp(AppPalette? other, double t) => t < 0.5 || other == null ? this : other;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: p.background,
    onSurface: p.text,
    error: AppColors.error,
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    extensions: [p],
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    dialogTheme: DialogThemeData(backgroundColor: p.card),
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
        foregroundColor: AppColors.onSecondary,
        minimumSize: const Size(220, 56),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 18),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.accentText, textStyle: const TextStyle(fontSize: 17)),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    textTheme: TextTheme(bodyMedium: TextStyle(color: p.text)),
  );
}
