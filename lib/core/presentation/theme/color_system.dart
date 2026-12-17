import 'package:material_ui/material_ui.dart';

/// 🎨 RELIV ASCENITY COLOR SYSTEM — OCEAN DEPTH DESIGN
/// 
/// A sophisticated color palette inspired by ocean depths and teal horizons.
/// Optimized for WCAG AAA Accessibility and modern Interaction Design (IxD).
///
/// DESIGN STRATEGY (60-30-10 Rule):
/// • 60% Neutral: Oxford Navy (Dark) / Cloud White (Light) - Reduces eye strain
/// • 30% Secondary: Navy Teal (Dark) / Snow White (Light) - Content hierarchy
/// • 10% Accent: Electric Cyan / Honolulu Blue - Clear Call-to-Actions (CTA)

class AppColors {
  // ════════════════════════════════════════════════════════════════════════════════
  // PRIMITIVES (The Raw Palette)
  // ════════════════════════════════════════════════════════════════════════════════
  
  // BRAND — OCEAN DEPTH
  static const Color honoluluBlue = Color(0xFF027BCE); // Primary Brand
  static const Color electricCyan = Color(0xFF00E5FF); // High-vis Accent (Dark Mode)
  static const Color deepTeal     = Color(0xFF115E6E); // Interactive Surface
  static const Color softTeal     = Color(0xFF14B8A6); // Secondary Brand
  
  // NEUTRALS — BACKGROUNDS
  static const Color oxfordNavy   = Color(0xFF051B2C); // Darkest Background
  static const Color navyTeal     = Color(0xFF0A2535); // Card Surface (Dark)
  static const Color slateGrey    = Color(0xFF64748B); // Muted Text
  static const Color cloudWhite   = Color(0xFFF1F5F9); // Light Background
  static const Color snowWhite    = Color(0xFFFFFFFF); // Light Surface

  // SEMANTIC — FUNCTIONAL
  static const Color success      = Color(0xFF10B981); // Emerald
  static const Color warning      = Color(0xFFF59E0B); // Amber
  static const Color error        = Color(0xFFEF4444); // Red
  static const Color info         = Color(0xFF3B82F6); // Blue

  // Backward-compatible aliases used by legacy screens.
  static const Color snow = snowWhite;
  static const Color tealShimmer = softTeal;
  static const Color tealBreeze = deepTeal;
  static const Color honolulu = honoluluBlue;

  // ════════════════════════════════════════════════════════════════════════════════
  // INTERACTION GRADIENTS (IxD Polish)
  // ════════════════════════════════════════════════════════════════════════════════
  
  /// 🌊 Primary Action Gradient (High Confidence)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [honoluluBlue, Color(0xFF00A3FF)],
  );

  /// 🌙 Midnight Depth (Background Texture)
  static const LinearGradient midnightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [oxfordNavy, Color(0xFF021019)],
  );

  /// ✨ "Glow" Effect for Active States (Dark Mode)
  static LinearGradient activeGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      electricCyan.withValues(alpha: 0.15),
      honoluluBlue.withValues(alpha: 0.05),
    ],
  );
}

class ColorSystem {
  // ════════════════════════════════════════════════════════════════════════════════
  // LIGHT MODE — Clean, Airy, Focused
  // ════════════════════════════════════════════════════════════════════════════════
  static const ColorPalette light = ColorPalette(
    // 60% Background
    background: AppColors.cloudWhite,
    scaffold:   AppColors.cloudWhite,
    
    // 30% Surface (Cards/Sheets)
    surface:    AppColors.snowWhite,
    surfaceVariant: Color(0xFFE2E8F0), // Subtle borders/dividers
    
    // 10% Primary (Action)
    primary:    AppColors.honoluluBlue,
    onPrimary:  Colors.white,
    
    // Text Hierarchy (Contrast Optimized)
    textPrimary:   Color(0xFF0F172A), // Almost Black (High Contrast)
    textSecondary: Color(0xFF475569), // Slate (Readable)
    textTertiary:  Color(0xFF94A3B8), // Muted
    
    // Functional
    success: AppColors.success,
    error:   AppColors.error,
    warning: AppColors.warning,
    info:    AppColors.info,
    
    // Interaction
    focusRing: AppColors.honoluluBlue, // Focus outline
    overlay:   Color(0x1A027BCE),      // Touch ripples
  );

  // ════════════════════════════════════════════════════════════════════════════════
  // DARK MODE — Immersive, OLED-Friendly, Neon Accents
  // ════════════════════════════════════════════════════════════════════════════════
  static const ColorPalette dark = ColorPalette(
    // 60% Background
    background: AppColors.oxfordNavy,
    scaffold:   AppColors.oxfordNavy,
    
    // 30% Surface (Cards/Sheets)
    surface:    AppColors.navyTeal,
    surfaceVariant: Color(0xFF1E3A50), // Subtle borders/dividers
    
    // 10% Primary (Action)
    // UX Note: Brighter Cyan is used here because standard Blue has low visibility on dark backgrounds
    primary:    AppColors.electricCyan, 
    onPrimary:  AppColors.oxfordNavy,   // Text on primary button (Black text on Cyan button is easiest to read)
    
    // Text Hierarchy
    textPrimary:   Color(0xFFF8FAFC), // Off-white (Reduces eye burn)
    textSecondary: Color(0xFFCBD5E1), // Light Grey
    textTertiary:  Color(0xFF64748B), // Muted Blue-Grey
    
    // Functional
    success: Color(0xFF34D399), // Brighter Green for Dark Mode
    error:   Color(0xFFF87171), // Brighter Red for Dark Mode
    warning: AppColors.warning,
    info:    AppColors.info,
    
    // Interaction
    focusRing: AppColors.electricCyan,
    overlay:   Color(0x2600E5FF),
  );

  /// Helper to get palette based on context
  static ColorPalette of(BuildContext context) => 
      Theme.of(context).brightness == Brightness.light ? light : dark;
}

/// 📦 IMMUTABLE PALETTE OBJECT
/// Encapsulates all color tokens for safe usage across the app.
@immutable
class ColorPalette extends ThemeExtension<ColorPalette> {
  final Color background;
  final Color scaffold;
  final Color surface;
  final Color surfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color success;
  final Color error;
  final Color warning;
  final Color info;
  final Color focusRing;
  final Color overlay;

  const ColorPalette({
    required this.background,
    required this.scaffold,
    required this.surface,
    required this.surfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
    required this.focusRing,
    required this.overlay,
  });

  // Backward-compatible semantic aliases used in older UI modules.
  Color get border => surfaceVariant;
  Color get disabled => textTertiary.withValues(alpha: 0.6);
  Color get foodColor => success;
  Color get activityColor => info;
  Color get medicationColor => warning;

  @override
  ColorPalette copyWith({
    Color? background,
    Color? scaffold,
    Color? surface,
    Color? surfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? success,
    Color? error,
    Color? warning,
    Color? info,
    Color? focusRing,
    Color? overlay,
  }) {
    return ColorPalette(
      background: background ?? this.background,
      scaffold: scaffold ?? this.scaffold,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      focusRing: focusRing ?? this.focusRing,
      overlay: overlay ?? this.overlay,
    );
  }

  @override
  ThemeExtension<ColorPalette> lerp(ThemeExtension<ColorPalette>? other, double t) {
    if (other is! ColorPalette) return this;
    return ColorPalette(
      background: Color.lerp(background, other.background, t)!,
      scaffold: Color.lerp(scaffold, other.scaffold, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
    );
  }
}