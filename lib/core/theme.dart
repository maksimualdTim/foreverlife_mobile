import 'package:flutter/material.dart';

abstract final class C {
  static const bg = Color(0xFFF8F8FC);
  static const surface = Colors.white;
  static const ink = Color(0xFF10101C);
  static const muted = Color(0xFF686880);
  static const purple = Color(0xFF8136D8);
  static const purpleDark = Color(0xFF6010AC);
  static const lavender = Color(0xFFF0E6FC);
  static const lavenderSoft = Color(0xFFF6EEFD);
  static const border = Color(0xFFECEDF4);
  static const green = Color(0xFF168453);
  static const red = Color(0xFFCF4160);
  static const gold = Color(0xFFE6BF6B);
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8136D8), Color(0xFF8136D8)],
  );
}

ThemeData appTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: C.purple,
    brightness: Brightness.light,
    surface: C.surface,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: C.bg,
    fontFamily: 'Gilroy',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontSize: 34,
          height: 1.06,
          fontWeight: FontWeight.w800,
          color: C.ink),
      headlineMedium: TextStyle(
          fontSize: 28, height: 1.1, fontWeight: FontWeight.w800, color: C.ink),
      titleLarge:
          TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: C.ink),
      titleMedium:
          TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.ink),
      bodyMedium: TextStyle(fontSize: 14, color: C.ink),
    ),
    cardColor: C.surface,
    dividerColor: C.border,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFAF8FE),
      enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: C.border),
          borderRadius: BorderRadius.circular(14)),
      focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: C.purple),
          borderRadius: BorderRadius.circular(14)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );
}

BoxDecoration whiteCard({double radius = 20, Color? fill}) => BoxDecoration(
      color: fill ?? C.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: C.border, width: .8),
      boxShadow: const [
        BoxShadow(
            color: Color(0x05000000), blurRadius: 15, offset: Offset(0, 4))
      ],
    );
