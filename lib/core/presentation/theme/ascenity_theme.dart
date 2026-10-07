import 'package:flutter/material.dart';

/// Ascenity Design System - Theme Provider
/// This file defines the complete theme system for the Ascenity mobile app.

class AscenityColors {
  static const Color honolulu = Color(0xFF027BCE);
  static const Color robin = Color(0xFF1CCAD8);
  static const Color phthalo = Color(0xFF0F4C81);
  static const Color oxford = Color(0xFF0A2239);
  static const Color snow = Color(0xFFFFFAFA);
  static const Color emerald = Color(0xFF10B981);

  static Color oxfordWithAlpha(double alpha) => oxford.withValues(alpha: alpha);
  static Color snowWithAlpha(double alpha) => snow.withValues(alpha: alpha);

  static Color oxfordText = oxfordWithAlpha(0.9);
  static Color oxfordSecondary = oxfordWithAlpha(0.7);
  static Color oxfordTertiary = oxfordWithAlpha(0.6);
  static Color oxfordDisabled = oxfordWithAlpha(0.4);

  static Color snowText = snowWithAlpha(0.9);
  static Color snowSecondary = snowWithAlpha(0.8);
  static Color snowTertiary = snowWithAlpha(0.7);
  static Color snowDisabled = snowWithAlpha(0.6);

  static Color overlayLight = oxfordWithAlpha(0.05);
  static Color overlayMedium = oxfordWithAlpha(0.1);
  static Color overlayStrong = oxfordWithAlpha(0.2);
  static Color border = oxfordWithAlpha(0.15);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [honolulu, robin],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [robin, phthalo],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient tertiaryGradient = LinearGradient(
    colors: [phthalo, oxford],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient quaternaryGradient = LinearGradient(
    colors: [oxford, honolulu],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Map<String, Color> moodColors = {
    'Joy': honolulu,
    'Calm': robin,
    'Anxious': oxford,
    'Tired': phthalo,
    'Excited': emerald,
  };
}

class AscenityRadius {
  static const double xs = 4.0;
  static const double sm = 6.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double xl = 16.0;
  static const double xxl = 20.0;
  static const double full = 9999.0;

  static BorderRadius get button => BorderRadius.circular(full);
  static BorderRadius get card => BorderRadius.circular(xl);
  static BorderRadius get cardSm => BorderRadius.circular(lg);
  static BorderRadius get input => BorderRadius.circular(md);
  static BorderRadius get tag => BorderRadius.circular(full);
  static BorderRadius get chip => BorderRadius.circular(sm);
}

class AscenitySpacing {
  static const double none = 0;
  static const double xxxs = 2;
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double xxxxl = 48;
  static const double jumbo = 64;

  static const EdgeInsets screenMargin = EdgeInsets.all(md);
  static const EdgeInsets screenMarginHorizontal = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets screenMarginVertical = EdgeInsets.symmetric(vertical: md);

  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingSmall = EdgeInsets.all(sm);
  static const EdgeInsets cardPaddingLarge = EdgeInsets.all(xl);

  static const EdgeInsets inputPadding = EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: xl, vertical: sm);
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(horizontal: xs, vertical: xxs);

  static double scale(double size, BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return size * 0.9;
    if (width > 600) return size * 1.1;
    return size;
  }
}

class AscenityShadows {
  // Shadow system removed for cleaner, minimalist UI
}

class AscenityTextStyles {
  static const String fontFamily = 'Inter';

  static TextStyle heading1({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle heading2({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle heading3({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle heading4({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle bodyLarge({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle button({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1,
        color: color,
      );

  static TextStyle caption({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.33,
        letterSpacing: 0.4,
        color: color,
      );

  static TextStyle overline({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 1.6,
        letterSpacing: 1.0,
        color: color,
      );

  static TextStyle get emphasized => const TextStyle(fontWeight: FontWeight.w600);
  static TextStyle get deemphasized => TextStyle(
        fontWeight: FontWeight.w400,
        color: AscenityColors.oxfordSecondary,
      );
}

class AscenityButtons {
  static ButtonStyle primaryButton() => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.oxfordWithAlpha(0.3);
          }
          return AscenityColors.honolulu;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.snowWithAlpha(0.7);
          }
          return AscenityColors.snow;
        }),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: AscenityRadius.button,
          ),
        ),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          AscenitySpacing.buttonPadding,
        ),
        elevation: WidgetStateProperty.resolveWith<double>((states) {
          if (states.contains(WidgetState.pressed)) {
            return 0.0;
          }
          return 2.0;
        }),
        overlayColor: WidgetStateProperty.all<Color>(
          AscenityColors.snowWithAlpha(0.1),
        ),
      );

  static ButtonStyle secondaryButton() => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.overlayMedium;
          }
          return AscenityColors.snow;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.oxfordDisabled;
          }
          return AscenityColors.oxford;
        }),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: AscenityRadius.button,
            side: BorderSide(
              color: AscenityColors.border,
              width: 1.0,
            ),
          ),
        ),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          AscenitySpacing.buttonPadding,
        ),
        elevation: WidgetStateProperty.resolveWith<double>((states) => 0.0),
        overlayColor: WidgetStateProperty.all<Color>(
          AscenityColors.overlayLight,
        ),
      );

  static ButtonStyle textButton() => ButtonStyle(
        backgroundColor: WidgetStateProperty.all<Color>(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.oxfordDisabled;
          }
          return AscenityColors.honolulu;
        }),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: AscenityRadius.button,
          ),
        ),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.symmetric(horizontal: AscenitySpacing.xs, vertical: AscenitySpacing.xxs),
        ),
        overlayColor: WidgetStateProperty.all<Color>(
          AscenityColors.overlayLight,
        ),
      );

  static Decoration gradientButtonDecoration() => BoxDecoration(
        gradient: AscenityColors.primaryGradient,
        borderRadius: AscenityRadius.button,
      );

  static ButtonStyle iconButton() => ButtonStyle(
        backgroundColor: WidgetStateProperty.all<Color>(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AscenityColors.oxfordDisabled;
          }
          return AscenityColors.oxford;
        }),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AscenityRadius.full),
          ),
        ),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          const EdgeInsets.all(AscenitySpacing.xs),
        ),
        overlayColor: WidgetStateProperty.all<Color>(
          AscenityColors.overlayLight,
        ),
      );
}

class AscenityInputs {
  static InputDecoration textFieldDecoration({
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: AscenitySpacing.inputPadding,
        border: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: BorderSide(color: AscenityColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: BorderSide(color: AscenityColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: const BorderSide(color: AscenityColors.honolulu, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: BorderSide(color: Colors.red.shade300),
        ),
        filled: true,
        fillColor: AscenityColors.snow,
        labelStyle: AscenityTextStyles.bodyMedium(color: AscenityColors.oxfordSecondary),
        hintStyle: AscenityTextStyles.bodyMedium(color: AscenityColors.oxfordDisabled),
      );
}

class AscenityCards {
  static BoxDecoration standard({
    Color? color,
    BorderRadius? borderRadius,
    Gradient? gradient,
  }) => BoxDecoration(
        color: color ?? AscenityColors.snow,
        borderRadius: borderRadius ?? AscenityRadius.card,
        gradient: gradient,
        border: Border.all(color: AscenityColors.border),
      );

  static BoxDecoration elevated({
    Color? color,
    BorderRadius? borderRadius,
    Gradient? gradient,
  }) => BoxDecoration(
        color: color ?? AscenityColors.snow,
        borderRadius: borderRadius ?? AscenityRadius.card,
        gradient: gradient,
      );

  static BoxDecoration subtle({
    Color? color,
    BorderRadius? borderRadius,
    Gradient? gradient,
  }) => BoxDecoration(
        color: color ?? AscenityColors.snowWithAlpha(0.7),
        borderRadius: borderRadius ?? AscenityRadius.cardSm,
        gradient: gradient,
        border: Border.all(color: AscenityColors.border),
      );

  static BoxDecoration moodCard({
    required Color moodColor,
    bool isSelected = false,
  }) => BoxDecoration(
        color: AscenityColors.snow,
        borderRadius: AscenityRadius.cardSm,
        border: Border.all(
          color: isSelected ? moodColor : AscenityColors.border,
          width: isSelected ? 2.0 : 1.0,
        ),
      );
}

class AscenityAnimations {
  // Durations
  static const Duration durationShortest = Duration(milliseconds: 150);
  static const Duration durationShort = Duration(milliseconds: 250);
  static const Duration durationStandard = Duration(milliseconds: 300);
  static const Duration durationMedium = Duration(milliseconds: 500);
  static const Duration durationLong = Duration(milliseconds: 700);

  // Curves
  static const Curve curveStandard = Curves.easeOutCubic;
  static const Curve curveDecelerate = Curves.easeOutQuint;
  static const Curve curveAccelerate = Curves.easeInQuint;
  static const Curve curveBounce = Curves.elasticOut;

  static Widget fadeInTransition({
    required Widget child,
    required Animation<double> animation,
    Offset? offset,
  }) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: AscenityAnimations.curveStandard,
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: offset ?? const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: AscenityAnimations.curveStandard,
        )),
        child: child,
      ),
    );
  }
}

class AscenityTheme {
  static AscenityThemeData of(BuildContext context) {
    return AscenityThemeProvider.of(context);
  }

  static ThemeData materialTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color primaryColor = AscenityColors.honolulu;
    final Color backgroundColor = isDark ? AscenityColors.oxford : AscenityColors.snow;
    final Color surfaceColor = isDark ? const Color(0xFF14324D) : Colors.white;
    final Color textColor = isDark ? AscenityColors.snow : AscenityColors.oxford;
    final Color secondaryTextColor = isDark ? AscenityColors.snowSecondary : AscenityColors.oxfordSecondary;

    return ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primaryColor,
        onPrimary: AscenityColors.snow,
        secondary: AscenityColors.robin,
        onSecondary: AscenityColors.oxford,
        error: Colors.red.shade400,
        onError: Colors.white,
        surface: backgroundColor,
        onSurface: textColor,
      ),
      fontFamily: AscenityTextStyles.fontFamily,
      textTheme: TextTheme(
        displayLarge: AscenityTextStyles.heading1(color: textColor),
        displayMedium: AscenityTextStyles.heading2(color: textColor),
        displaySmall: AscenityTextStyles.heading3(color: textColor),
        headlineMedium: AscenityTextStyles.heading4(color: textColor),
        titleLarge: AscenityTextStyles.heading4(color: textColor),
        titleMedium: AscenityTextStyles.bodyLarge(color: textColor),
        titleSmall: AscenityTextStyles.bodyMedium(color: textColor),
        bodyLarge: AscenityTextStyles.bodyLarge(color: textColor),
        bodyMedium: AscenityTextStyles.bodyMedium(color: textColor),
        bodySmall: AscenityTextStyles.bodySmall(color: textColor),
        labelLarge: AscenityTextStyles.button(color: textColor),
        labelMedium: AscenityTextStyles.caption(color: secondaryTextColor),
        labelSmall: AscenityTextStyles.overline(color: secondaryTextColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: AscenityButtons.primaryButton(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: AscenityButtons.secondaryButton(),
      ),
      textButtonTheme: TextButtonThemeData(
        style: AscenityButtons.textButton(),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: AscenityButtons.iconButton(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: AscenitySpacing.inputPadding,
        border: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: BorderSide(color: AscenityColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AscenityRadius.input,
          borderSide: BorderSide(color: AscenityColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AscenityRadius.md)),
          borderSide: BorderSide(color: AscenityColors.honolulu, width: 2.0),
        ),
        filled: true,
        fillColor: surfaceColor,
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AscenityRadius.card,
          side: BorderSide(color: AscenityColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AscenityColors.overlayMedium,
        labelStyle: AscenityTextStyles.caption(color: textColor),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        shape: RoundedRectangleBorder(
          borderRadius: AscenityRadius.tag,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AscenityColors.snowWithAlpha(0.1) : AscenityColors.border,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: secondaryTextColor,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: secondaryTextColor,
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      brightness: brightness,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        elevation: 0,
        titleTextStyle: AscenityTextStyles.heading3(color: textColor),
        iconTheme: IconThemeData(color: textColor),
      ),
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}

class AscenityThemeData {
  final ThemeData materialTheme;
  final Brightness brightness;
  final bool isDark;

  AscenityThemeData({
    required this.materialTheme,
    required this.brightness,
  }) : isDark = brightness == Brightness.dark;

  Color get primaryColor => AscenityColors.honolulu;
  Color get accentColor => AscenityColors.robin;
  Color get backgroundColor => isDark ? AscenityColors.oxford : AscenityColors.snow;
  Color get cardColor => isDark ? const Color(0xFF14324D) : Colors.white;
  Color get textColor => isDark ? AscenityColors.snow : AscenityColors.oxford;
  Color get secondaryTextColor => isDark ? AscenityColors.snowSecondary : AscenityColors.oxfordSecondary;
  Color get borderColor => AscenityColors.border;

  TextStyle get heading1 => AscenityTextStyles.heading1(color: textColor);
  TextStyle get heading2 => AscenityTextStyles.heading2(color: textColor);
  TextStyle get heading3 => AscenityTextStyles.heading3(color: textColor);
  TextStyle get heading4 => AscenityTextStyles.heading4(color: textColor);
  TextStyle get bodyLarge => AscenityTextStyles.bodyLarge(color: textColor);
  TextStyle get bodyMedium => AscenityTextStyles.bodyMedium(color: textColor);
  TextStyle get bodySmall => AscenityTextStyles.bodySmall(color: textColor);
  TextStyle get button => AscenityTextStyles.button(color: textColor);
  TextStyle get caption => AscenityTextStyles.caption(color: secondaryTextColor);
  TextStyle get overline => AscenityTextStyles.overline(color: secondaryTextColor);
}

class AscenityThemeProvider extends InheritedWidget {
  final AscenityThemeData theme;

  const AscenityThemeProvider({
    Key? key,
    required Widget child,
    required this.theme,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(AscenityThemeProvider oldWidget) => theme != oldWidget.theme;

  static AscenityThemeData of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AscenityThemeProvider>();
    if (provider == null) {
      throw Exception('No AscenityThemeProvider found in context');
    }
    return provider.theme;
  }

  static AscenityThemeProvider light({required Widget child}) {
    final materialTheme = AscenityTheme.materialTheme(Brightness.light);
    return AscenityThemeProvider(
      theme: AscenityThemeData(
        materialTheme: materialTheme,
        brightness: Brightness.light,
      ),
      child: child,
    );
  }

  static AscenityThemeProvider dark({required Widget child}) {
    final materialTheme = AscenityTheme.materialTheme(Brightness.dark);
    return AscenityThemeProvider(
      theme: AscenityThemeData(
        materialTheme: materialTheme,
        brightness: Brightness.dark,
      ),
      child: child,
    );
  }
}
