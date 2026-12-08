import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/design_system/app_colors.dart';

/// Mousa Store Typography Scale (Readex Pro for unified AR / EN support)
abstract class AppTypography {
  /// Bundled variable font family declared in pubspec.yaml (assets/fonts/).
  static const String fontFamily = 'ReadexPro';

  static TextStyle _font({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    Color color = AppColorTokens.textPrimary,
    double letterSpacing = 0,
    List<FontFeature>? fontFeatures,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height / fontSize,
    color: color,
    letterSpacing: letterSpacing,
    fontFeatures: fontFeatures,
  );

  // Scale Definitions (fontSize / lineHeight) — balanced for AR & EN readability
  static TextStyle display({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 32,
    color: color,
  );

  static TextStyle h1({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28,
    color: color,
  );

  static TextStyle h2({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 24,
    color: color,
  );

  static TextStyle h3({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 22,
    color: color,
  );

  static TextStyle bodyLarge({Color color = AppColorTokens.textPrimary}) =>
      _font(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 24,
        color: color,
      );

  static TextStyle body({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 22,
    color: color,
  );

  static TextStyle bodySmall({Color color = AppColorTokens.textSecondary}) =>
      _font(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 20,
        color: color,
      );

  static TextStyle label({Color color = AppColorTokens.textPrimary}) => _font(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 18,
    color: color,
  );

  static TextStyle caption({Color color = AppColorTokens.textMuted}) => _font(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18,
    color: color,
  );

  static TextStyle button({Color color = AppColorTokens.background}) => _font(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20,
    color: color,
  );

  static TextStyle price({Color color = AppColorTokens.primary}) => _font(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle overline({Color color = AppColorTokens.textMuted}) => _font(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16,
    color: color,
  );
}
