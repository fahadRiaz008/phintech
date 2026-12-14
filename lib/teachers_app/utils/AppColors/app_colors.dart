import 'package:flutter/material.dart';

/// Phintech theme — the Reports colour scheme, now project-wide
/// (Fahad, 2026-12-14): teal-led with violet / pink / green / red
/// accents on a soft blue-grey background. No orange anywhere.
class AppColors {
  /// Reports teal — the main brand colour.
  static const Color primary = Color(0xFF0E7C86);

  /// Deep teal — gradient partner / dark variant of [primary].
  static const Color primaryDark = Color(0xFF155E75);

  /// Lighter teal for gradient ends and glows.
  static const Color primaryLight = Color(0xFF12808C);

  static const Color background = Color(0xFFF7F8FC);
  static const Color white = Colors.white;

  static const Color textPrimary = Color(0xFF171A2C);
  static const Color textSecondary = Color(0xFF858A9A);
  static const Color border = Color(0xFFE9EAF1);

  // Feature colours, harmonised with the teal-led scheme.
  static const Color classes = Color(0xFF6D28D9); // deep violet
  static const Color homework = Color(0xFF00A896); // teal-green
  static const Color calendar = Color(0xFF168AAD); // blue-teal
  static const Color timetable = Color(0xFF7C5CFC); // violet
  static const Color datesheet = Color(0xFFE76F9A); // soft pink

  static const Color notification = Color(0xFFE5484D); // reports red
  static const Color fees = Color(0xFF2E9E5B); // reports green
  static const Color attendance = Color(0xFF8B5CF6); // reports violet

  /// Deep violet — attendance identity gradient start (2026-12-14
  /// refresh: deep violet -> violet -> teal, inside the teal theme).
  static const Color attendanceDeep = Color(0xFF6D28D9);

  static const LinearGradient attendanceGradient = LinearGradient(
    colors: [Color(0xFF6D28D9), Color(0xFF8B5CF6), Color(0xFF0E7C86)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const Color results = Color(0xFFDB2777); // reports pink
  static const Color reports = Color(0xFF0E7C86); // = primary teal

  /// Teal → deep teal, exactly the Reports header band gradient.
  static const LinearGradient welcomeGradient = LinearGradient(
    colors: [Color(0xFF0E7C86), Color(0xFF155E75)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
