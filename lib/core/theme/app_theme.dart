import 'package:flutter/material.dart';
import 'package:scamlens/core/theme/verdict_colors.dart';

/// Material 3 theme factory for ScamLens.
abstract final class AppTheme {
  static const Color _seedColor = Color(0xFF0F766E);

  /// Light Material 3 theme with fixed [VerdictColors].
  static ThemeData light() => _buildTheme(
    brightness: Brightness.light,
    verdictColors: VerdictColors.light,
  );

  /// Dark Material 3 theme with fixed [VerdictColors].
  static ThemeData dark() => _buildTheme(
    brightness: Brightness.dark,
    verdictColors: VerdictColors.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required VerdictColors verdictColors,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[verdictColors],
    );
  }
}
