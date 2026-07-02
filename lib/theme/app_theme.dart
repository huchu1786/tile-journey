import 'package:flutter/material.dart';

// ── Tiles Club – Design System ────────────────────────────────────────────────
// Single source of truth for colours, gradients, shadows and text styles.

class AppTheme {
  AppTheme._();

  // ── Core Background Palette ─────────────────────────────────────────────────
  static const Color bgDeep     = Color(0xFF080B1A); // darkest
  static const Color bgMid      = Color(0xFF0F1530); // mid navy
  static const Color bgPurple   = Color(0xFF1A0E3B); // purple-navy
  static const Color bgTeal     = Color(0xFF051E35); // deep teal

  // ── Accent Colours ──────────────────────────────────────────────────────────
  static const Color neonBlue   = Color(0xFF00D4FF); // electric cyan-blue
  static const Color neonPink   = Color(0xFFFF2D78); // hot pink
  static const Color neonGold   = Color(0xFFFFD700); // gold
  static const Color neonGreen  = Color(0xFF00FF9D); // mint green
  static const Color neonPurple = Color(0xFFBE4BDB); // vivid purple
  static const Color softWhite  = Color(0xFFE8EEFF); // slight blue-white

  // ── Glass Surface ───────────────────────────────────────────────────────────
  static Color glassFill   = Colors.white.withOpacity(0.07);
  static Color glassBorder = Colors.white.withOpacity(0.15);

  // ── Gradients ───────────────────────────────────────────────────────────────
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgDeep, bgPurple, bgMid],
  );

  static const LinearGradient playButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00D4FF), Color(0xFF0066FF), Color(0xFF7B2FFF)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
  );

  static const LinearGradient headerGlassGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x22FFFFFF), Color(0x0AFFFFFF)],
  );

  // ── Shadows ─────────────────────────────────────────────────────────────────
  static List<BoxShadow> neonBlueShadow = [
    BoxShadow(
      color: neonBlue.withOpacity(0.55),
      blurRadius: 28,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: const Color(0xFF0044CC).withOpacity(0.5),
      blurRadius: 0,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> goldShadow = [
    BoxShadow(
      color: neonGold.withOpacity(0.5),
      blurRadius: 16,
      spreadRadius: 1,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> glassCardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.35),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  // ── Border Radius ───────────────────────────────────────────────────────────
  static const double radiusXS = 8;
  static const double radiusSM = 12;
  static const double radiusMD = 16;
  static const double radiusLG = 24;
  static const double radiusXL = 32;
  static const double radiusXXL = 40;

  // ── Text Styles ─────────────────────────────────────────────────────────────
  static const TextStyle displayTitle = TextStyle(
    fontSize: 54,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    letterSpacing: 6,
    height: 1.0,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.5,
  );

  static const TextStyle labelBold = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: 1.2,
  );

  static const TextStyle labelSoft = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: Color(0xAAE8EEFF),
    letterSpacing: 0.8,
  );

  // ── Glass container helper ──────────────────────────────────────────────────
  static BoxDecoration glassDecoration({
    double radius = radiusMD,
    Color? borderColor,
    List<BoxShadow>? shadows,
    Gradient? gradient,
  }) {
    return BoxDecoration(
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.09),
              Colors.white.withOpacity(0.04),
            ],
          ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.14),
        width: 1.5,
      ),
      boxShadow: shadows ?? glassCardShadow,
    );
  }
}
