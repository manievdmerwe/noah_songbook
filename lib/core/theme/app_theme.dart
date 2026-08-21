import 'package:flutter/material.dart';

/// App theming.
///
/// The driving constraint is that lyrics get read from a phone held at arm's
/// length, in a dim hall, by people of every age — so lyric text is large,
/// generously line-spaced and high-contrast by default, and the user can scale
/// it further. That is a deliberate departure from stock Material sizing.
class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF1B5E5A);

  /// Multipliers offered by the lyric text-size control.
  static const List<double> lyricScaleSteps = [0.9, 1.0, 1.15, 1.3, 1.5, 1.75];
  static const double defaultLyricScale = 1.0;

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      listTileTheme: const ListTileThemeData(
        // Comfortable tap targets: song lists get scrolled and tapped quickly,
        // often one-handed while standing.
        minVerticalPadding: 12,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: const ChipThemeData(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      dividerTheme: const DividerThemeData(space: 1, thickness: 1),
    );
  }

  /// Text style for a line of lyric, scaled by the user's preference.
  static TextStyle lyricLine(BuildContext context, double scale) {
    final base = Theme.of(context).textTheme.titleMedium!;
    return base.copyWith(
      fontSize: (base.fontSize ?? 16) * scale,
      height: 1.55,
      fontWeight: FontWeight.w400,
    );
  }

  /// Refrains are visually distinct so a singer can find the chorus instantly
  /// rather than re-reading to work out where they are.
  static TextStyle refrainLine(BuildContext context, double scale) {
    return lyricLine(context, scale).copyWith(
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  static TextStyle stanzaLabel(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Theme.of(context).textTheme.labelSmall!.copyWith(
          color: scheme.onSurfaceVariant,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
        );
  }

  /// Monospaced, tabular song number so a scrolling list stays aligned.
  static TextStyle songNumber(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        );
  }
}
