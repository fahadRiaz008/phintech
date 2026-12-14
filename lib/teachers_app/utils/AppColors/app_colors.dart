import 'package:flutter/material.dart';

/// Phintech theme — teal-led with deep, rich accents (Fahad,
/// 2026-12-14): no light pastel/pink colours and no purple
/// shades; feature colours are navy, royal blue, emerald,
/// burgundy and deep green. No orange anywhere. Gold is
/// reserved for the hadith card and medals.
///
/// Dark mode: every colour is a brightness-aware getter driven
/// by [AppColors.dark], which ThemeController sets from the
/// saved user choice. Dark surfaces are deep teal-navy (never
/// pure black), cards sit one step lighter, and feature colours
/// brighten just enough to stay readable on dark cards.
class AppColors {
  /// Global brightness flag, set by ThemeController before the
  /// first frame and whenever the user toggles Dark Mode.
  static bool dark = false;

  static Color _c(Color light, Color darkColor) => dark ? darkColor : light;

  /// Reports teal — the main brand colour (brightened in dark).
  static Color get primary => _c(const Color(0xFF0E7C86), const Color(0xFF1FA8B5));

  /// Deep teal — gradient partner / dark variant of [primary].
  static Color get primaryDark =>
      _c(const Color(0xFF155E75), const Color(0xFF0E7C86));

  /// Slightly deeper teal for gradient ends and glows.
  static Color get primaryLight =>
      _c(const Color(0xFF0B6E7A), const Color(0xFF2AA5B1));

  static Color get background =>
      _c(const Color(0xFFF7F8FC), const Color(0xFF0B1420));

  /// Card / sheet surface (white in light, deep teal-navy in dark).
  static Color get white => _c(Colors.white, const Color(0xFF16232F));

  /// Slightly raised card surface for layered dark UI.
  static Color get surfaceRaised =>
      _c(Colors.white, const Color(0xFF1C2E3E));

  /// Muted wash for chips, input fills and tinted strips.
  static Color get surfaceMuted =>
      _c(const Color(0xFFF1F4F8), const Color(0xFF1A2A3A));

  /// Text-field fill.
  static Color get inputFill =>
      _c(const Color(0xFFF4F7FA), const Color(0xFF14222F));

  /// Soft shadow colour (near-invisible in dark; borders carry
  /// the separation there).
  static Color get shadow =>
      _c(const Color(0xFF102A43), const Color(0xFF000000));

  static Color get textPrimary =>
      _c(const Color(0xFF171A2C), const Color(0xFFE8EEF2));
  static Color get textSecondary =>
      _c(const Color(0xFF858A9A), const Color(0xFF9AA8B5));
  static Color get border => _c(const Color(0xFFE9EAF1), const Color(0xFF26364A));

  // Feature colours: deep and mature, harmonised with teal.
  static Color get classes => _c(const Color(0xFF2F3E5C), const Color(0xFF93A9CC));
  static Color get homework => _c(const Color(0xFF047857), const Color(0xFF2FBF9B));
  static Color get calendar => _c(const Color(0xFF0369A1), const Color(0xFF38A3D1));
  static Color get timetable => _c(const Color(0xFF1D4ED8), const Color(0xFF5B8DEF));
  static Color get datesheet => _c(const Color(0xFF9F1239), const Color(0xFFD65A7F));

  static Color get notification =>
      _c(const Color(0xFFE5484D), const Color(0xFFF26D6D));
  static Color get fees => _c(const Color(0xFF15803D), const Color(0xFF3CB371));
  static Color get attendance => _c(const Color(0xFF1E40AF), const Color(0xFF5B8DEF));

  /// Navy — attendance identity gradient start (navy -> royal
  /// blue -> teal; the purple shade was removed 2026-12-14).
  static Color get attendanceDeep => const Color(0xFF172554);

  static LinearGradient get attendanceGradient => const LinearGradient(
    colors: [Color(0xFF172554), Color(0xFF1D4ED8), Color(0xFF0E7C86)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static Color get results => _c(const Color(0xFF881337), const Color(0xFFD65A7F));
  static Color get reports => primary;

  /// Semantic accents kept distinct without light/purple shades:
  /// leave = royal blue, unpaid = burgundy, draft = slate.
  static Color get leave => timetable;
  static Color get unpaid => datesheet;
  static Color get draft => _c(const Color(0xFF475569), const Color(0xFF94A3B8));

  /// Teal → deep teal, exactly the Reports header band gradient.
  static LinearGradient get welcomeGradient => LinearGradient(
    colors: dark
        ? const [Color(0xFF0B6E7A), Color(0xFF155E75)]
        : const [Color(0xFF0E7C86), Color(0xFF155E75)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
