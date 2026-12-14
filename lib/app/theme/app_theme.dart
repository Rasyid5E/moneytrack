import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Theme utama aplikasi MoneyTrack.
///
/// Menggunakan Material 3 (useMaterial3: true) sesuai
/// MoneyTrack Development Blueprint #7.
class AppTheme {
  AppTheme._();

  static ThemeData darkTheme() => _build(true);
  static ThemeData light() => _build(false);
  static ThemeData _build(bool dark) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: dark ? null : AppColors.primary,
      secondary: dark ? null : AppColors.secondary,
      error: dark ? null : AppColors.danger,
      surface: dark ? null : AppColors.surface,
    );

    final surface = scheme.surface;
    final border = dark ? scheme.outlineVariant : AppColors.border;
    final foreground = dark ? scheme.onSurface : AppColors.textPrimary;
    final muted = dark ? scheme.onSurfaceVariant : AppColors.textSecondary;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? scheme.surfaceContainerLowest
          : AppColors.background,

      // --- AppBar ---
      appBarTheme: AppBarThemeData(
        backgroundColor: surface,
        foregroundColor: foreground,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),

      // --- Card ---
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // --- Input ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),

      // --- Tombol (default FilledButton) ---
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52), // Control height blueprint
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // --- Bottom Navigation ---
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Roboto',
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.primary : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.primary : muted,
          );
        }),
      ),

      // --- Divider ---
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    );
  }
}
