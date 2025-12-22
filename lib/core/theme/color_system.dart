import 'package:flutter/material.dart';

/// 🎨 RELIV ASCENITY COLOR SYSTEM — OCEAN DEPTH DESIGN
/// 
/// A sophisticated color palette inspired by ocean depths and teal horizons.
/// Deep blues, vibrant cyans, and teal accents create a refined aquatic aesthetic.
///
/// ASCENITY + TEAL PALETTE:
/// • Honolulu Blue (#027BCE) → Primary ocean depth
/// • Robin Cyan (#1CCAD8) → Vibrant tropical waters
/// • Teal Breeze (#14B8A6) → Cool teal differentiation
/// • Phthalo Blue (#0F4C81) → Deep sea blue
/// • Oxford Navy (#0A2239) → Midnight ocean
/// • Snow White (#FFFAFA) → Pure clarity
/// • Emerald (#10B981) → Success and growth
///
/// DESIGN PHILOSOPHY:
/// • Depth through oceanic color harmony
/// • Sophisticated blue-to-teal gradients
/// • Premium feel with aquatic elegance
/// • Cool, calming dark UI with teal accents

class AppColors {
  // ════════════════════════════════════════════════════════════════════════════════
  // ASCENITY + TEAL PALETTE (Ocean Depth Colors)
  // ════════════════════════════════════════════════════════════════════════════════
  
  // Primary ocean colors (Ascenity base)
  static const Color honolulu = Color(0xFF027BCE);       // Primary action color
  static const Color robin = Color(0xFF1CCAD8);          // Vibrant accent
  static const Color phthalo = Color(0xFF0F4C81);        // Deep secondary
  static const Color oxford = Color(0xFF0A2239);         // Dark background
  static const Color snow = Color(0xFFFFFAFA);           // Light background
  
  // Teal differentiation colors (added teal tints)
  static const Color tealBreeze = Color(0xFF14B8A6);     // Teal-500 accent
  static const Color tealShimmer = Color(0xFF2DD4BF);    // Teal-400 light
  static const Color tealDepth = Color(0xFF0F766E);      // Teal-700 deep
  static const Color aquaMist = Color(0xFFCCFBF1);       // Teal-100 subtle
  static const Color deepCyan = Color(0xFF0891B2);       // Cyan-600 rich
  
  // Enhanced neutrals with teal undertones
  static const Color navyTeal = Color(0xFF0C3B4A);       // Oxford + teal
  static const Color slateBlue = Color(0xFF1E3A5F);      // Slate with blue
  static const Color mistGrey = Color(0xFFECFDFD);       // Teal-tinted white
  static const Color cloudWhite = Color(0xFFF0FDFA);     // Soft teal white
  
  // Status colors
  static const Color emerald = Color(0xFF10B981);        // Success
  static const Color amber = Color(0xFFF59E0B);          // Warning
  static const Color ruby = Color(0xFFEF4444);           // Error
  static const Color sapphire = Color(0xFF3B82F6);       // Info
  
  // ════════════════════════════════════════════════════════════════════════════════
  // OCEAN GRADIENTS (Aquatic Depth Transitions 🌊)
  // ════════════════════════════════════════════════════════════════════════════════
  
  /// 🌊 Ocean gradient - Primary Honolulu to Robin flow
  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [honolulu, robin],
  );
  
  /// 🏝️ Tropical gradient - Robin to Teal vibrance
  static const LinearGradient tropicalGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [robin, tealBreeze],
  );
  
  /// ✨ Teal shimmer - Teal accent gradient
  static const LinearGradient tealShimmerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tealBreeze, tealShimmer],
  );
  
  /// 🌙 Midnight ocean - Deep dark mode gradient
  static const LinearGradient midnightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [oxford, navyTeal],
  );
  
  /// 💎 Deep waters - Phthalo to Oxford depth
  static const LinearGradient deepWatersGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [phthalo, oxford],
  );
  
  /// 🌫️ Subtle ocean mist - For soft backgrounds
  static LinearGradient subtleOcean = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      honolulu.withValues(alpha: 0.05),
      tealBreeze.withValues(alpha: 0.05),
    ],
  );
  
  /// 🔮 Teal glow - For dark mode glows
  static LinearGradient tealGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      tealBreeze.withValues(alpha: 0.15),
      robin.withValues(alpha: 0.12),
    ],
  );
}

class ColorSystem {
  // ════════════════════════════════════════════════════════════════════════════════
  // LIGHT MODE PALETTE — Ocean Clarity
  // ════════════════════════════════════════════════════════════════════════════════

  static const ColorPalette light = ColorPalette(
    // Core Ocean Colors
    primary: AppColors.honolulu,        // Primary actions, CTAs
    accent: AppColors.tealBreeze,       // Teal accent highlights
    background: AppColors.cloudWhite,   // Soft teal-tinted background
    surface: AppColors.snow,            // Cards, sheets, inputs - crisp snow

    // Text & Content
    textPrimary: AppColors.oxford,      // Headings, primary content
    textSecondary: AppColors.phthalo,   // Body text, secondary labels
    textTertiary: AppColors.slateBlue,  // Hints, disabled text

    // Semantic Colors
    success: AppColors.emerald,
    warning: AppColors.amber,
    error: AppColors.ruby,
    info: AppColors.robin,

    // Component Colors
    border: AppColors.aquaMist,         // Teal-tinted borders
    divider: AppColors.slateBlue,       // Subtle dividers
    disabled: AppColors.slateBlue,      // Disabled states
    overlay: AppColors.oxford,          // Overlays at low opacity

    // Functional Colors for Activity Types
    activityColor: AppColors.deepCyan,  // Cyan for activity
    foodColor: AppColors.emerald,       // Fresh green for nutrition
    medicationColor: AppColors.honolulu, // Honolulu blue for medication
  );

  // ════════════════════════════════════════════════════════════════════════════════
  // DARK MODE PALETTE — Midnight Ocean (Enhanced Cool Dark UI)
  // ════════════════════════════════════════════════════════════════════════════════

  static const ColorPalette dark = ColorPalette(
    // Core Ocean Colors - Enhanced dark with teal accents
    primary: AppColors.tealShimmer,     // Vibrant teal primary
    accent: AppColors.robin,            // Bright robin cyan accent
    background: AppColors.oxford,       // Deep midnight ocean canvas
    surface: AppColors.navyTeal,        // Elevated teal-tinted surfaces

    // Text & Content
    textPrimary: AppColors.snow,        // Crisp snow white headings
    textSecondary: AppColors.tealShimmer, // Teal-tinted body text
    textTertiary: AppColors.deepCyan,   // Muted cyan hints

    // Semantic Colors
    success: AppColors.emerald,
    warning: AppColors.amber,
    error: AppColors.ruby,
    info: AppColors.robin,

    // Component Colors
    border: AppColors.tealDepth,        // Deep teal borders
    divider: AppColors.navyTeal,        // Deep ocean dividers
    disabled: AppColors.slateBlue,      // Muted disabled
    overlay: AppColors.tealBreeze,      // Teal glows

    // Functional Colors
    activityColor: AppColors.deepCyan,
    foodColor: AppColors.emerald,
    medicationColor: AppColors.robin,
  );

  // ════════════════════════════════════════════════════════════════════════════════
  // STATIC THEME-AWARE ACCESSORS
  // ════════════════════════════════════════════════════════════════════════════════

  /// Get the current color palette based on brightness
  static ColorPalette forBrightness(Brightness brightness) {
    return brightness == Brightness.light ? light : dark;
  }

  /// Get a color from BuildContext theme
  static ColorPalette fromContext(BuildContext context) {
    return forBrightness(Theme.of(context).brightness);
  }
}

/// 🎯 COLOR PALETTE CLASS
///
/// Immutable palette containing all themed colors. Use this to ensure consistent
/// theming across light and dark modes.
class ColorPalette {
  // Core Colors
  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  // Semantic
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  // Components
  final Color border;
  final Color divider;
  final Color disabled;
  final Color overlay;

  // Functional
  final Color activityColor;
  final Color foodColor;
  final Color medicationColor;

  const ColorPalette({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.border,
    required this.divider,
    required this.disabled,
    required this.overlay,
    required this.activityColor,
    required this.foodColor,
    required this.medicationColor,
  });

  // ════════════════════════════════════════════════════════════════════════════════
  // OPACITY HELPERS (For creating depth with transparency)
  // ════════════════════════════════════════════════════════════════════════════════

  Color get textWithOpacity75 => textSecondary.withValues(alpha: 0.75);
  Color get textWithOpacity50 => textTertiary.withValues(alpha: 0.50);
  Color get borderWithOpacity => border.withValues(alpha: 0.15);
  Color get dividerWithOpacity => divider.withValues(alpha: 0.10);
  Color get overlayLight => overlay.withValues(alpha: 0.05);
  Color get overlayMedium => overlay.withValues(alpha: 0.15);
  Color get overlayHeavy => overlay.withValues(alpha: 0.40);
}
