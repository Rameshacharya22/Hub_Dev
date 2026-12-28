import 'package:material_ui/material_ui.dart';

class HubColors {
  const HubColors._();

  static const brand = Color(0xFF00565A);
  static const canvas = Color(0xFFF3F4F6);
  static const ink = Color(0xFF242A30);
  static const muted = Color(0xFF707A82);
  static const border = Color(0xFFE0E3E6);
  static const error = Color(0xFFB42318);
  static const errorSurface = Color(0xFFFEF3F2);
}

ThemeData buildHubTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: HubColors.brand,
        brightness: Brightness.light,
      ).copyWith(
        primary: HubColors.brand,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: HubColors.ink,
        error: HubColors.error,
        onError: Colors.white,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: HubColors.canvas,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: HubColors.ink,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        color: HubColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: HubColors.muted, fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(color: HubColors.muted, fontSize: 14, height: 1.5),
      labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.fromLTRB(16, 19, 16, 16),
      labelStyle: const TextStyle(color: HubColors.muted, fontSize: 14),
      floatingLabelStyle: const TextStyle(color: HubColors.muted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HubColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HubColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HubColors.brand, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HubColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HubColors.error, width: 1.5),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HubColors.ink,
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: HubColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HubColors.brand,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
