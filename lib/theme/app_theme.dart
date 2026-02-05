import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _primaryBlue = Color(0xFF4A90E2);
const Color _primaryNavy = Color(0xFF2C3E50);
const Color _accentGold = Color(0xFFF6C343);

class AppColors {
  AppColors._();

  static const AppTheme light = AppTheme(
    text: Color(0xFF1A202C),
    textSecondary: Color(0xFF718096),
    textDisabled: Color(0xFFCBD5E0),
    buttonText: Color(0xFFFFFFFF),
    tabIconDefault: Color(0xFF718096),
    tabIconSelected: _primaryBlue,
    link: _primaryBlue,
    primary: _primaryBlue,
    primaryNavy: _primaryNavy,
    accent: _accentGold,
    error: Color(0xFFE53E3E),
    success: Color(0xFF48BB78),
    backgroundRoot: Color(0xFFF0F4F8),
    backgroundDefault: Color(0xFFFFFFFF),
    backgroundSecondary: Color(0xFFF7F9FB),
    backgroundTertiary: Color(0xFFE8EFF5),
    border: Color(0xFFE2E8F0),
    shadow: Color(0x14000000),
  );

  static const AppTheme dark = AppTheme(
    text: Color(0xFFECEDEE),
    textSecondary: Color(0xFF9BA1A6),
    textDisabled: Color(0xFF687076),
    buttonText: Color(0xFFFFFFFF),
    tabIconDefault: Color(0xFF9BA1A6),
    tabIconSelected: Color(0xFF0A84FF),
    link: Color(0xFF0A84FF),
    primary: Color(0xFF0A84FF),
    primaryNavy: Color(0xFF4A5568),
    accent: _accentGold,
    error: Color(0xFFFC8181),
    success: Color(0xFF68D391),
    backgroundRoot: Color(0xFF1A1B1E),
    backgroundDefault: Color(0xFF2D2E32),
    backgroundSecondary: Color(0xFF3A3B40),
    backgroundTertiary: Color(0xFF48494E),
    border: Color(0xFF404244),
    shadow: Color(0x4D000000),
  );
}

class AppTheme {
  final Color text;
  final Color textSecondary;
  final Color textDisabled;
  final Color buttonText;
  final Color tabIconDefault;
  final Color tabIconSelected;
  final Color link;
  final Color primary;
  final Color primaryNavy;
  final Color accent;
  final Color error;
  final Color success;
  final Color backgroundRoot;
  final Color backgroundDefault;
  final Color backgroundSecondary;
  final Color backgroundTertiary;
  final Color border;
  final Color shadow;

  const AppTheme({
    required this.text,
    required this.textSecondary,
    required this.textDisabled,
    required this.buttonText,
    required this.tabIconDefault,
    required this.tabIconSelected,
    required this.link,
    required this.primary,
    required this.primaryNavy,
    required this.accent,
    required this.error,
    required this.success,
    required this.backgroundRoot,
    required this.backgroundDefault,
    required this.backgroundSecondary,
    required this.backgroundTertiary,
    required this.border,
    required this.shadow,
  });
}

class Spacing {
  Spacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double inputHeight = 48;
  static const double buttonHeight = 48;
}

class BorderRadiusValues {
  BorderRadiusValues._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 9999;
}

class AppShadows {
  AppShadows._();
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0x14000000),
          offset: const Offset(0, 2),
          blurRadius: 8,
          spreadRadius: 0,
        ),
      ];
  static List<BoxShadow> get cardLarge => [
        BoxShadow(
          color: const Color(0x1F000000),
          offset: const Offset(0, 4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
      ];
}

/// Typography styles matching the React Native app (Inter font).
class AppTypography {
  AppTypography._();

  static TextStyle get hero => GoogleFonts.inter(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
      );
  static TextStyle get h1 => GoogleFonts.inter(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w700,
      );
  static TextStyle get h2 => GoogleFonts.inter(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
      );
  static TextStyle get h3 => GoogleFonts.inter(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      );
  static TextStyle get h4 => GoogleFonts.inter(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
      );
  static TextStyle get body => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      );
  static TextStyle get small => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      );
  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      );
  static TextStyle get link => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      );
  static TextStyle get button => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      );

  static TextStyle styleFor(ThemedTextType type) {
    switch (type) {
      case ThemedTextType.hero:
        return hero;
      case ThemedTextType.h1:
        return h1;
      case ThemedTextType.h2:
        return h2;
      case ThemedTextType.h3:
        return h3;
      case ThemedTextType.h4:
        return h4;
      case ThemedTextType.body:
        return body;
      case ThemedTextType.small:
        return small;
      case ThemedTextType.caption:
        return caption;
      case ThemedTextType.link:
        return link;
      case ThemedTextType.button:
        return button;
    }
  }
}

enum ThemedTextType {
  hero,
  h1,
  h2,
  h3,
  h4,
  body,
  small,
  caption,
  link,
  button,
}
