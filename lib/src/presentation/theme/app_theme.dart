import 'package:flutter/material.dart';

class AppTheme {
  static const _ink = Color(0xFF101820);
  static const _paper = Color(0xFFF6F1E8);
  static const _petrol = Color(0xFF0E5F5A);
  static const _sunset = Color(0xFFE26D3D);
  static const _electric = Color(0xFF4CC9F0);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _petrol,
      primary: _petrol,
      secondary: _sunset,
      tertiary: _electric,
      surface: _paper,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: _paper,
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _sunset,
      brightness: Brightness.dark,
      primary: _sunset,
      secondary: _petrol,
      tertiary: _electric,
      surface: _ink,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: _ink,
    );
  }
}
