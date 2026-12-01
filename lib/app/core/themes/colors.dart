import 'package:flutter/material.dart' as flutter;

abstract interface class AppPalette {
  flutter.Color get primary;
  flutter.Color get primaryDark;
  flutter.Color get secondary;
  flutter.Color get accent;

  flutter.Color get background;
  flutter.Color get surface;
  flutter.Color get card;
  flutter.Color get elevated;

  flutter.Color get textPrimary;
  flutter.Color get textSecondary;
  flutter.Color get textMuted;
  flutter.Color get onPrimary;

  flutter.Color get income;
  flutter.Color get expense;
  flutter.Color get warning;
  flutter.Color get info;
  flutter.Color get success;
  flutter.Color get error;

  flutter.Color get divider;
  flutter.Color get border;

  flutter.Color get shadowDark;
  flutter.Color get shadowLight;

  flutter.Color get disabled;
  flutter.Color get overlay;
}

/// Central source of truth for application colors.
class ColorManager {
  ColorManager._();

  static const LightPalette light = LightPalette();
  static const DarkPalette dark = DarkPalette();
}

class LightPalette implements AppPalette {
  const LightPalette();

  // Brand
  @override
  final flutter.Color primary = const flutter.Color(0xFF5265D5);
  @override
  final flutter.Color primaryDark = const flutter.Color(0xFF3949AB);
  @override
  final flutter.Color secondary = const flutter.Color(0xFF13A889);
  @override
  final flutter.Color accent = const flutter.Color(0xFF20BFA5);

  // Backgrounds and surfaces
  @override
  final flutter.Color background = const flutter.Color(0xFFF2F4FA);
  @override
  final flutter.Color surface = const flutter.Color(0xFFF8F9FD);
  @override
  final flutter.Color card = const flutter.Color(0xFFF2F4FA);
  @override
  final flutter.Color elevated = const flutter.Color(0xFFFFFFFF);

  // Text
  @override
  final flutter.Color textPrimary = const flutter.Color(0xFF202642);
  @override
  final flutter.Color textSecondary = const flutter.Color(0xFF727A94);
  @override
  final flutter.Color textMuted = const flutter.Color(0xFFA3A9BB);
  @override
  final flutter.Color onPrimary = const flutter.Color(0xFFFFFFFF);

  // Financial indicators
  @override
  final flutter.Color income = const flutter.Color(0xFF159D78);
  @override
  final flutter.Color expense = const flutter.Color(0xFFE15D6C);
  @override
  final flutter.Color warning = const flutter.Color(0xFFE6A23C);
  @override
  final flutter.Color info = const flutter.Color(0xFF438EDB);
  @override
  final flutter.Color success = const flutter.Color(0xFF159D78);
  @override
  final flutter.Color error = const flutter.Color(0xFFD94B5B);

  // Borders and dividers
  @override
  final flutter.Color divider = const flutter.Color(0xFFE1E5F0);
  @override
  final flutter.Color border = const flutter.Color(0xFFE5E8F1);

  // Neumorphic shadows
  @override
  final flutter.Color shadowDark = const flutter.Color(0xFFD5D9E5);
  @override
  final flutter.Color shadowLight = const flutter.Color(0xFFFFFFFF);

  // Components
  @override
  final flutter.Color disabled = const flutter.Color(0xFFDDE1EB);
  @override
  final flutter.Color overlay = const flutter.Color(0x1A202642);
}

class DarkPalette implements AppPalette {
  const DarkPalette();

  // Brand
  @override
  final flutter.Color primary = const flutter.Color(0xFF8795FF);
  @override
  final flutter.Color primaryDark = const flutter.Color(0xFF6878E8);
  @override
  final flutter.Color secondary = const flutter.Color(0xFF42D6B3);
  @override
  final flutter.Color accent = const flutter.Color(0xFF54DCC0);

  // Backgrounds and surfaces
  @override
  final flutter.Color background = const flutter.Color(0xFF111522);
  @override
  final flutter.Color surface = const flutter.Color(0xFF191F30);
  @override
  final flutter.Color card = const flutter.Color(0xFF1C2436);
  @override
  final flutter.Color elevated = const flutter.Color(0xFF252E43);

  // Text
  @override
  final flutter.Color textPrimary = const flutter.Color(0xFFF1F3FC);
  @override
  final flutter.Color textSecondary = const flutter.Color(0xFFADB5CC);
  @override
  final flutter.Color textMuted = const flutter.Color(0xFF78829D);
  @override
  final flutter.Color onPrimary = const flutter.Color(0xFF111522);

  // Financial indicators
  @override
  final flutter.Color income = const flutter.Color(0xFF42D6A4);
  @override
  final flutter.Color expense = const flutter.Color(0xFFFF7887);
  @override
  final flutter.Color warning = const flutter.Color(0xFFFFC46B);
  @override
  final flutter.Color info = const flutter.Color(0xFF76B9FF);
  @override
  final flutter.Color success = const flutter.Color(0xFF42D6A4);
  @override
  final flutter.Color error = const flutter.Color(0xFFFF7887);

  // Borders and dividers
  @override
  final flutter.Color divider = const flutter.Color(0xFF30394E);
  @override
  final flutter.Color border = const flutter.Color(0xFF343E55);

  // Neumorphic shadows
  @override
  final flutter.Color shadowDark = const flutter.Color(0xFF0B0F19);
  @override
  final flutter.Color shadowLight = const flutter.Color(0xFF252D40);

  // Components
  @override
  final flutter.Color disabled = const flutter.Color(0xFF343B4D);
  @override
  final flutter.Color overlay = const flutter.Color(0x66000000);
}
