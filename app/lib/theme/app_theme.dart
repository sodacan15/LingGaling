import 'package:flutter/material.dart';

/// Palette from the LingGaling Design Bible (draft).
class AppColors {
  final Color bg;
  final Color surface;
  final Color surfaceHigh;
  final Color text;
  final Color textMuted;
  final Color primary;
  final Color accent;
  final Color success;
  final Color warning;
  final Color error;
  final Color outline;
  final Color headerStart;
  final Color headerEnd;

  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.outline,
    required this.headerStart,
    required this.headerEnd,
  });

  /// Dark theme (follows the system).
  static const AppColors dark = AppColors(
    bg: Color(0xFF0C0827),
    surface: Color(0xFF14194D),
    surfaceHigh: Color(0xFF25387A),
    text: Color(0xFFEEF0FF),
    textMuted: Color(0xFFB9BCE8),
    primary: Color(0xFF4FBDC3),
    accent: Color(0xFFA9A3F0),
    success: Color(0xFF21EA96),
    warning: Color(0xFFE8B07A),
    error: Color(0xFFF29BB8),
    outline: Color(0xFF7F87D9),
    headerStart: Color(0xFF0C0827),
    headerEnd: Color(0xFF25387A),
  );

  /// Light theme.
  static const AppColors light = AppColors(
    bg: Color(0xFFF3F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFE6ECF6),
    text: Color(0xFF14194D),
    textMuted: Color(0xFF4A4F85),
    primary: Color(0xFF0E7C74),
    accent: Color(0xFF4B43A8),
    success: Color(0xFF13795B),
    warning: Color(0xFF8A4B1F),
    error: Color(0xFFA3294F),
    outline: Color(0xFF6B73A8),
    headerStart: Color(0xFF14194D),
    headerEnd: Color(0xFF0E7C74),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Serif style for Ilocano input and result terms.
TextStyle serifStyle(
  BuildContext context, {
  double size = 28,
  FontWeight weight = FontWeight.w600,
  Color? color,
}) {
  final colors = AppColors.of(context);
  return TextStyle(
    fontFamily: 'SourceSerif4',
    fontSize: size,
    height: size >= 28 ? 36 / 28 : 28 / 20,
    fontWeight: weight,
    color: color ?? colors.text,
  );
}

/// Monospace style for the technical view.
TextStyle monoStyle(BuildContext context, {double size = 13}) {
  final colors = AppColors.of(context);
  return TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: const <String>['Consolas', 'Menlo', 'Courier New'],
    fontSize: size,
    height: 20 / 13,
    color: colors.text,
  );
}

/// Surface card with the light-theme soft shadow from the design bible.
BoxDecoration surfaceDecoration(BuildContext context, {double radius = 24}) {
  final colors = AppColors.of(context);
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: colors.surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: dark
        ? null
        : const <BoxShadow>[
            BoxShadow(
              color: Color(0x1414194D),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
  );
}

ThemeData buildAppTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;
  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: 'Inter',
  );

  final textTheme = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: colors.bg,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.bg,
      secondary: colors.accent,
      onSecondary: colors.bg,
      error: colors.error,
      onError: colors.bg,
      surface: colors.surface,
      onSurface: colors.text,
    ),
    textTheme: textTheme.copyWith(
      titleLarge: textTheme.titleLarge?.copyWith(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        color: colors.text,
      ),
      titleMedium: textTheme.titleMedium?.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        color: colors.text,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        color: colors.text,
      ),
      bodyMedium: textTheme.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        color: colors.text,
      ),
      bodySmall: textTheme.bodySmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        color: colors.textMuted,
      ),
      labelLarge: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: colors.text,
      ),
      labelMedium: textTheme.labelMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: colors.textMuted,
      ),
      labelSmall: textTheme.labelSmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        color: colors.textMuted,
      ),
    ),
    dividerColor: colors.outline.withValues(alpha: 0.35),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}
