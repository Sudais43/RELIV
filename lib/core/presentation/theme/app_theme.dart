import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_system.dart';

class AppTheme {
  // Prevent instantiation
  AppTheme._();

  // ════════════════════════════════════════════════════════════════════════════════
  // THEME-AWARE COLOR ACCESSOR
  // ════════════════════════════════════════════════════════════════════════════════

  static ColorPalette colors(BuildContext context) {
    return ColorSystem.of(context);
  }

  // Backward compatibility accessors
  static const Color primary = AppColors.honoluluBlue;
  static const Color accent = AppColors.electricCyan;
  static const Color background = AppColors.cloudWhite;
  static const Color surface = AppColors.snowWhite;
  static const Color textDark = AppColors.oxfordNavy;
  static const Color textLight = AppColors.slateGrey;

  // ════════════════════════════════════════════════════════════════════════════════
  // PREMIUM VISUAL HELPERS (Gradients & Glows)
  // ════════════════════════════════════════════════════════════════════════════════

  /// 🌊 Ocean gradient decoration - Use for hero elements & primary CTAs
  static BoxDecoration oceanGradientDecoration({
    double borderRadius = 16,
    bool withShadow = true,
    Gradient? customGradient,
  }) {
    return BoxDecoration(
      gradient: customGradient ?? AppColors.primaryGradient,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: withShadow
          ? [
              BoxShadow(
                color: AppColors.honoluluBlue.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );
  }

  /// 🌊 Ocean accent border decoration - Use for active cards/list items
  static BoxDecoration oceanAccentDecoration({
    required BuildContext context,
    double borderRadius = 20,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark
          ? AppColors.navyTeal.withValues(alpha: 0.95)
          : AppColors.snowWhite,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border(
        left: BorderSide(
          color: isDark ? AppColors.electricCyan : AppColors.honoluluBlue,
          width: 4,
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // TEXT STYLES (Hierarchical & Theme-Aware)
  // ════════════════════════════════════════════════════════════════════════════════

  static TextStyle header({
    BuildContext? context,
    bool isDark = false,
    Color? color,
  }) {
    final bool actualIsDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : isDark;
    return GoogleFonts.poppins(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color:
          color ?? (actualIsDark ? AppColors.snowWhite : AppColors.oxfordNavy),
      height: 1.2,
      letterSpacing: -0.3,
    );
  }

  static TextStyle subHeader({
    BuildContext? context,
    bool isDark = false,
    Color? color,
  }) {
    final bool actualIsDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : isDark;
    return GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color:
          color ?? (actualIsDark ? AppColors.snowWhite : AppColors.oxfordNavy),
      height: 1.3,
      letterSpacing: -0.2,
    );
  }

  static TextStyle body({
    BuildContext? context,
    bool isDark = false,
    Color? color,
  }) {
    final bool actualIsDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : isDark;
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color:
          color ?? (actualIsDark ? AppColors.slateGrey : AppColors.slateGrey),
      height: 1.5,
    );
  }

  static TextStyle caption({
    BuildContext? context,
    bool isDark = false,
    Color? color,
  }) {
    final bool actualIsDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : isDark;
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color:
          color ?? (actualIsDark ? AppColors.slateGrey : AppColors.slateGrey),
      height: 1.4,
    );
  }

  static TextStyle overline({
    BuildContext? context,
    bool isDark = false,
    Color? color,
  }) {
    final bool actualIsDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : isDark;
    return GoogleFonts.poppins(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color:
          color ?? (actualIsDark ? AppColors.slateGrey : AppColors.slateGrey),
      letterSpacing: 0.5,
      height: 1.5,
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // LIGHT THEME
  // ════════════════════════════════════════════════════════════════════════════════

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.honoluluBlue,
      scaffoldBackgroundColor: AppColors.cloudWhite,

      // ════ COLOR SCHEME ════
      colorScheme: const ColorScheme.light(
        primary: AppColors.honoluluBlue,
        onPrimary: Colors.white,
        secondary: AppColors.softTeal,
        onSecondary: Colors.white,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.snowWhite,
        onSurface: AppColors.oxfordNavy,
        onSurfaceVariant: AppColors.slateGrey,
      ),

      // ════ APP BAR ════
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cloudWhite,
        foregroundColor: AppColors.oxfordNavy,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.oxfordNavy,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: AppColors.oxfordNavy),
      ),

      // ════ PRIMARY BUTTON (CTA) ════
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.honoluluBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: AppColors.honoluluBlue.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ════ SECONDARY BUTTON ════
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.honoluluBlue,
          side: const BorderSide(color: AppColors.softTeal, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ════ TEXT BUTTON ════
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.honoluluBlue,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      // ════ INPUT FIELDS ════
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.snowWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.honoluluBlue.withValues(alpha: 0.8),
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        labelStyle: GoogleFonts.poppins(
          color: AppColors.slateGrey,
          fontSize: 14,
        ),
        hintStyle: GoogleFonts.poppins(
          color: AppColors.slateGrey,
          fontSize: 14,
        ),
        prefixIconColor: AppColors.honoluluBlue,
        suffixIconColor: AppColors.softTeal,
      ),

      // ════ CARD ════
      cardTheme: CardThemeData(
        color: AppColors.snowWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
        shadowColor: AppColors.honoluluBlue.withValues(alpha: 0.12),
      ),

      // ════ BOTTOM NAVIGATION ════
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.snowWhite,
        selectedItemColor: AppColors.honoluluBlue,
        unselectedItemColor: AppColors.slateGrey,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),

      // ════ SWITCHES & CHECKBOXES ════
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.honoluluBlue;
          }
          return AppColors.slateGrey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.honoluluBlue.withValues(alpha: 0.5);
          }
          return const Color(0xFFE2E8F0);
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.honoluluBlue;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),

      // ════ DIVIDER ════
      dividerTheme: DividerThemeData(
        color: const Color(0xFFE2E8F0).withValues(alpha: 0.15),
        thickness: 1,
        space: 16,
      ),

      // ════ DIALOG ════
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.snowWhite,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      // ════ SNACKBAR ════
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.oxfordNavy,
        contentTextStyle: GoogleFonts.poppins(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        behavior: SnackBarBehavior.floating,
      ),

      // ════ TEXT THEME ════
      textTheme: TextTheme(
        displayLarge: header(isDark: false),
        displayMedium: header(isDark: false),
        displaySmall: subHeader(isDark: false),
        headlineMedium: subHeader(isDark: false),
        titleLarge: subHeader(isDark: false),
        titleMedium: body(isDark: false),
        titleSmall: caption(isDark: false),
        bodyLarge: body(isDark: false),
        bodyMedium: body(isDark: false),
        bodySmall: caption(isDark: false),
        labelLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        labelMedium: caption(isDark: false),
        labelSmall: overline(isDark: false),
      ),

      fontFamily: GoogleFonts.poppins().fontFamily,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // DARK THEME
  // ════════════════════════════════════════════════════════════════════════════════

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.electricCyan,
      scaffoldBackgroundColor: AppColors.oxfordNavy,

      // ════ COLOR SCHEME ════
      colorScheme: const ColorScheme.dark(
        primary: AppColors.electricCyan,
        onPrimary: AppColors.oxfordNavy,
        secondary: AppColors.honoluluBlue,
        onSecondary: Colors.white,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.navyTeal,
        onSurface: AppColors.snowWhite,
        onSurfaceVariant: AppColors.slateGrey,
      ),

      // ════ APP BAR ════
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.oxfordNavy,
        foregroundColor: AppColors.snowWhite,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.snowWhite,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: AppColors.snowWhite),
      ),

      // ════ PRIMARY BUTTON (CTA) ════
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricCyan,
          foregroundColor: AppColors.oxfordNavy,
          elevation: 0,
          shadowColor: AppColors.electricCyan.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ════ SECONDARY BUTTON ════
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.snowWhite,
          side: const BorderSide(color: AppColors.electricCyan, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // ════ TEXT BUTTON ════
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.electricCyan,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      // ════ INPUT FIELDS ════
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navyTeal.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.slateGrey, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.slateGrey, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.electricCyan.withValues(alpha: 0.9),
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 2.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        labelStyle: GoogleFonts.poppins(
          color: AppColors.slateGrey,
          fontSize: 14,
        ),
        hintStyle: GoogleFonts.poppins(
          color: AppColors.slateGrey,
          fontSize: 14,
        ),
        prefixIconColor: AppColors.electricCyan,
        suffixIconColor: AppColors.slateGrey,
      ),

      // ════ CARD ════
      cardTheme: CardThemeData(
        color: AppColors.navyTeal.withValues(alpha: 0.95),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
        shadowColor: AppColors.electricCyan.withValues(alpha: 0.15),
      ),

      // ════ BOTTOM NAVIGATION ════
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.navyTeal,
        selectedItemColor: AppColors.electricCyan,
        unselectedItemColor: AppColors.slateGrey,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),

      // ════ SWITCHES & CHECKBOXES ════
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan;
          }
          return AppColors.slateGrey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan.withValues(alpha: 0.5);
          }
          return AppColors.slateGrey;
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.electricCyan;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.oxfordNavy),
      ),

      // ════ DIVIDER ════
      dividerTheme: DividerThemeData(
        color: AppColors.slateGrey.withValues(alpha: 0.2),
        thickness: 1,
        space: 16,
      ),

      // ════ DIALOG ════
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.navyTeal,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // ════ SNACKBAR ════
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navyTeal,
        contentTextStyle: GoogleFonts.poppins(color: AppColors.snowWhite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      // ════ TEXT THEME ════
      textTheme: TextTheme(
        displayLarge: header(isDark: true),
        displayMedium: header(isDark: true),
        displaySmall: subHeader(isDark: true),
        headlineMedium: subHeader(isDark: true),
        titleLarge: subHeader(isDark: true),
        titleMedium: body(isDark: true),
        titleSmall: caption(isDark: true),
        bodyLarge: body(isDark: true),
        bodyMedium: body(isDark: true),
        bodySmall: caption(isDark: true),
        labelLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.oxfordNavy,
        ),
        labelMedium: caption(isDark: true),
        labelSmall: overline(isDark: true),
      ),

      fontFamily: GoogleFonts.poppins().fontFamily,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
