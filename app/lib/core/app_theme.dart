import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFFE53935);

  /// Primary, but dark enough for small text.
  static const alert = Color(0xFFC62828);
  static const primaryLight = Color(0xFFFFEAEA);
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF6F7F8);
  static const text = Color(0xFF1F2328);
  static const textMuted = Color(0xFF5B626B);
}

ThemeData buildAppTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    primaryContainer: AppColors.primaryLight,
    onPrimaryContainer: AppColors.text,
    secondaryContainer: AppColors.primaryLight,
    onSecondaryContainer: AppColors.text,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    // Menus from below, dialogs and the date picker.
    surfaceContainerLow: AppColors.background,
    surfaceContainerHigh: AppColors.background,
  );
  final radius = BorderRadius.circular(16);

  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Inter',
    // Inter is drawn for its own spacing, unlike the Material default font.
    typography: Typography.material2021(
      englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.surface,
      side: BorderSide(color: Colors.transparent, width: 2),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.text,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: _navigationColor(states)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _navigationColor(states),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

Color _navigationColor(Set<WidgetState> states) =>
    states.contains(WidgetState.selected)
    ? AppColors.primary
    : AppColors.textMuted;
