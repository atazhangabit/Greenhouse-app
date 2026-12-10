import 'package:flutter/material.dart';

/// Colors taken from the Figma frames (sky, grass, soil, water).
class SgColors {
  static const skyTop = Color(0xFF79D6E8);
  static const skyBottom = Color(0xFFEAF6FA);
  static const loginSky = Color(0xFF6FD9F0);
  static const cream = Color(0xFFFBF6EA);

  static const dark = Color(0xFF1B4332); // titles
  static const leaf = Color(0xFF3A9150); // main green button
  static const forest = Color(0xFF1E5C32); // dark green button
  static const mint = Color(0xFFE3F3E6);
  static const soil = Color(0xFF6A4630); // bottom bar and soil tile
  static const tomato = Color(0xFFE8412C);
  static const orange = Color(0xFFD9582B); // action button
  static const alertBg = Color(0xFFFBE3DD);
  static const water = Color(0xFF2E78C6);
  static const waterLight = Color(0xFFD6ECFA);
  static const sun = Color(0xFFF7C548);
  static const text = Color(0xFF1F2D24);
  static const mute = Color(0xFF6B7A70);
  static const line = Color(0xFFE2E8E4);
  static const beige = Color(0xFFF3EEDD);
  static const gold = Color(0xFFB8A33A);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SgColors.leaf,
      primary: SgColors.leaf,
    ),
    scaffoldBackgroundColor: SgColors.skyBottom,
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: SgColors.text,
          displayColor: SgColors.text,
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: SgColors.mute),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: SgColors.leaf,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: SgColors.dark,
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        side: const BorderSide(color: Color(0xFFBFD8C6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? SgColors.forest
            : const Color(0xFFB9C4BD),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}
