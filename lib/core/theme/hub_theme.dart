import 'package:material_ui/material_ui.dart';

/// Colours from the HUB Mobile style guide in Figma.
///
/// The dark values are the dark mode of the same Minimal design kit.
@immutable
class HubPalette extends ThemeExtension<HubPalette> {
  const HubPalette({
    required this.action,
    required this.accent,
    required this.emergency,
    required this.error,
    required this.ink,
    required this.muted,
    required this.surface,
    required this.canvas,
    required this.divider,
    required this.outline,
    required this.activeText,
    required this.successText,
    required this.pendingText,
    required this.dangerText,
  });

  static const light = HubPalette(
    action: Color(0xFF004B50),
    accent: Color(0xFF007867),
    emergency: Color(0xFF7A0916),
    error: Color(0xFFB71D18),
    ink: Color(0xFF1C252E),
    muted: Color(0xFF637381),
    surface: Color(0xFFFFFFFF),
    canvas: Color(0xFFF4F6F8),
    divider: Color(0x33919EAB),
    outline: Color(0x52919EAB),
    activeText: Color(0xFF004B50),
    successText: Color(0xFF065E49),
    pendingText: Color(0xFF7A4100),
    dangerText: Color(0xFF7A0916),
  );

  static const dark = HubPalette(
    action: Color(0xFF007867),
    accent: Color(0xFF5BE49B),
    emergency: Color(0xFFB71D18),
    error: Color(0xFFFFAC82),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFF919EAB),
    surface: Color(0xFF1C252E),
    canvas: Color(0xFF141A21),
    divider: Color(0x33919EAB),
    outline: Color(0x52919EAB),
    activeText: Color(0xFF5BE49B),
    successText: Color(0xFF77ED8B),
    pendingText: Color(0xFFFFD666),
    dangerText: Color(0xFFFFAC82),
  );

  final Color action;
  final Color accent;
  final Color emergency;
  final Color error;
  final Color ink;
  final Color muted;
  final Color surface;
  final Color canvas;
  final Color divider;
  final Color outline;
  final Color activeText;
  final Color successText;
  final Color pendingText;
  final Color dangerText;

  @override
  HubPalette copyWith() => this;

  @override
  HubPalette lerp(HubPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension HubThemeContext on BuildContext {
  HubPalette get hub => Theme.of(this).extension<HubPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildHubTheme([Brightness brightness = Brightness.light]) {
  final hub = brightness == Brightness.light
      ? HubPalette.light
      : HubPalette.dark;
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: hub.action,
        brightness: brightness,
      ).copyWith(
        primary: hub.accent,
        onPrimary: brightness == Brightness.light ? Colors.white : hub.canvas,
        surface: hub.surface,
        onSurface: hub.ink,
        onSurfaceVariant: hub.muted,
        error: hub.error,
        outline: hub.outline,
      );

  TextStyle style(double size, FontWeight weight, double line, [Color? color]) {
    return TextStyle(
      fontFamily: 'PublicSans',
      color: color ?? hub.ink,
      fontSize: size,
      fontWeight: weight,
      height: line / size,
      letterSpacing: 0,
    );
  }

  OutlineInputBorder inputBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final buttonText = style(14, FontWeight.w700, 24);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'PublicSans',
    colorScheme: colorScheme,
    scaffoldBackgroundColor: hub.canvas,
    extensions: [hub],
    textTheme: TextTheme(
      headlineMedium: style(24, FontWeight.w700, 36),
      headlineSmall: style(20, FontWeight.w700, 30),
      titleLarge: style(18, FontWeight.w600, 28),
      titleSmall: style(14, FontWeight.w600, 22),
      bodyLarge: style(15, FontWeight.w400, 22),
      bodyMedium: style(14, FontWeight.w400, 22),
      bodySmall: style(12, FontWeight.w400, 18, hub.muted),
      labelLarge: buttonText,
      labelSmall: style(12, FontWeight.w700, 20),
    ),
    dividerTheme: DividerThemeData(color: hub.divider, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      labelStyle: style(15, FontWeight.w400, 22, hub.muted),
      floatingLabelStyle: style(15, FontWeight.w600, 22, hub.muted),
      hintStyle: style(15, FontWeight.w400, 22, hub.muted),
      helperStyle: style(12, FontWeight.w400, 18, hub.muted),
      errorStyle: style(12, FontWeight.w400, 18, hub.error),
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: inputBorder(hub.outline),
      enabledBorder: inputBorder(hub.outline),
      disabledBorder: inputBorder(hub.divider),
      focusedBorder: inputBorder(hub.accent, 1.5),
      errorBorder: inputBorder(hub.error),
      focusedErrorBorder: inputBorder(hub.error, 1.5),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: hub.ink,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide(color: hub.outline),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: hub.action,
        foregroundColor: Colors.white,
        disabledBackgroundColor: hub.canvas,
        disabledForegroundColor: hub.muted,
        elevation: 0,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: hub.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: hub.surface,
      textStyle: style(14, FontWeight.w400, 22),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: hub.surface,
      actionTextColor: hub.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: hub.outline),
      ),
    ),
  );
}
