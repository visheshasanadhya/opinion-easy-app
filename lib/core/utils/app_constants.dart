import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/theme_controller.dart';

export 'app_asset.dart';

// ════════════════════════════════════════════════════════════
//  AppColor
// ════════════════════════════════════════════════════════════
class AppColor {
  AppColor._();

  static bool get isDark {
    try {
      if (Get.isRegistered<ThemeController>()) {
        return ThemeController.to.isDark;
      }
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } catch (_) {
      return true;
    }
  }

  static bool get _isDark => isDark;

  // Backgrounds
  static Color get scaffold =>
      _isDark ? const Color(0xFF000000) : const Color(0xFFF4F6F8);
  static Color get card =>
      _isDark ? const Color(0xFF141414) : const Color(0xFFFFFFFF);
  static Color get cardAlt =>
      _isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF1F5F9);
  static Color get cardLight =>
      _isDark ? const Color(0xFF242424) : const Color(0xFFE2E8F0);

  // Text
  static Color get textWhite =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);
  static Color get textGrey =>
      _isDark ? const Color(0xFF9E9E9E) : const Color(0xFF64748B);
  static Color get textMuted =>
      _isDark ? const Color(0xFF757575) : const Color(0xFF94A3B8);
  static Color get textDisabled =>
      _isDark ? const Color(0xFF616161) : const Color(0xFFCBD5E1);

  // Borders
  static Color get borderFaint =>
      _isDark ? const Color(0x14FFFFFF) : const Color(0x14000000);
  static Color get borderLight =>
      _isDark ? const Color(0x1AFFFFFF) : const Color(0x1A000000);
  static Color get borderStrong =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);

  // Brand
  static const Color primary = Color(0xFF6F63FF);
  static const Color blue = Color(0xFF4A90E2);
  static const Color purple = Color(0xFF6F63FF);

  // Semantic
  static const Color green = Color(0xFF4CAF50);
  static const Color red = Color(0xFFFF4757);
  static const Color orange = Color(0xFFFF9800);

  // Podium
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);

  // Base
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // Shimmer
  static Color get shimmerBase =>
      _isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE2E8F0);
  static Color get shimmerHighlight =>
      _isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF8FAFC);

  // Gradients
  static const List<Color> gradientNotif = [
    Color(0xFFFF512F),
    Color(0xFFDD2476),
  ];
  static List<Color> get gradientPurpleCard => _isDark
      ? const [Color(0xFF2E1C53), Color(0xFF1E1438)]
      : const [Color(0xFFF3E8FF), Color(0xFFEDE9FE)];

  // Helpers
  static Color whiteOp(double opacity) => _isDark
      ? Colors.white.withValues(alpha: opacity)
      : const Color(0xFF0F172A).withValues(alpha: opacity);
  static Color blackOp(double opacity) =>
      Colors.black.withValues(alpha: opacity);
}

// ════════════════════════════════════════════════════════════
//  AppText  —  text styles
// ════════════════════════════════════════════════════════════
class AppText {
  AppText._();

  // Display
  static TextStyle get display => TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        color: AppColor.textWhite,
        letterSpacing: -1.5,
        height: 1,
      );
  static TextStyle get displayMd => TextStyle(
        fontSize: 38,
        fontWeight: FontWeight.w800,
        color: AppColor.textWhite,
        letterSpacing: -1.5,
      );

  // Headings
  static TextStyle get h1 => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
        letterSpacing: -0.5,
      );
  static TextStyle get h2 => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
      );
  static TextStyle get h3 => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
        letterSpacing: -0.3,
      );
  static TextStyle get h4 => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColor.textWhite,
      );

  // Body
  static TextStyle get body => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColor.textWhite,
      );
  static TextStyle get bodyMd => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColor.textWhite,
      );
  static TextStyle get bodySm => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColor.textWhite,
      );

  // Labels
  static TextStyle get label => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColor.textWhite,
      );
  static TextStyle get labelSm => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColor.textWhite,
      );

  // Micro badge ("YOUR ANSWER", "LIVE")
  static TextStyle get micro => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
        letterSpacing: 0.4,
      );

  // Muted
  static TextStyle get caption => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColor.textGrey,
        height: 1.5,
      );
  static TextStyle get captionSm => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColor.textGrey,
        height: 1.4,
      );
  static TextStyle get hint => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColor.textMuted,
        letterSpacing: 0.3,
      );

  // Numbers
  static TextStyle get points => TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
      );
  static TextStyle get pointsSm => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColor.textWhite,
      );

  // Helpers
  static TextStyle colored(TextStyle style, Color color) =>
      style.copyWith(color: color);
  static TextStyle sized(TextStyle style, double size) =>
      style.copyWith(fontSize: size);
}

// ════════════════════════════════════════════════════════════
//  AppDeco  —  reusable BoxDecorations & constants
// ════════════════════════════════════════════════════════════
class AppDeco {
  AppDeco._();

  static const double radius = 14.0;
  static const double radiusLg = 20.0;
  static const double radiusSm = 8.0;

  /// Standard dark card with subtle border and adaptive light-mode shadow
  static BoxDecoration get card => BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColor.borderFaint),
        boxShadow: AppColor.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      );

  /// Card with slightly stronger border
  static BoxDecoration get cardBold => BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColor.borderLight),
      );

  /// Circle with border — icon containers, avatar rings
  static BoxDecoration get circleBorder => BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: AppColor.borderLight, width: 1.5),
        ),
      );

  /// Rounded square with border — icon boxes
  static BoxDecoration get squareBorder => BoxDecoration(
        borderRadius: BorderRadius.circular(radiusSm),
        border: Border.all(color: AppColor.borderLight, width: 1.5),
      );

  /// Inline border only — no fill
  static BoxDecoration borderOnly({double r = radius}) => BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: AppColor.borderLight),
      );
}
