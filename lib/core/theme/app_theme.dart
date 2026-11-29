import 'package:flutter/material.dart';

enum AppThemeMode { light, dark, sepia }

enum UrduFontFamily {
  jameelNoori('JameelNooriNastaleeq', 'جمیل نوری نستعلیق'),
  mehrNastaliq('MehrNastaliq', 'مہر نستعلیق'),
  alQalam('AlQalam', 'القلم قرآن فونٹ');

  const UrduFontFamily(this.familyName, this.displayName);
  final String familyName;
  final String displayName;
}

class AppTheme {
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color deepNavy = Color(0xFF0F172A);
  static const Color sepiaBg = Color(0xFFFBF5E6);
  static const Color sepiaSurface = Color(0xFFF4EAD2);
  static const Color sepiaText = Color(0xFF3B2F2F);

  static ThemeData buildTheme({
    required AppThemeMode mode,
    required UrduFontFamily fontFamily,
    required double fontScale,
  }) {
    final isDark = mode == AppThemeMode.dark;
    final isSepia = mode == AppThemeMode.sepia;

    final ColorScheme colorScheme = isDark
        ? ColorScheme.fromSeed(
            seedColor: primaryTeal,
            brightness: Brightness.dark,
            primary: const Color(0xFF2DD4BF),
            secondary: const Color(0xFF818CF8),
            surface: const Color(0xFF1E293B),
          )
        : isSepia
            ? ColorScheme.fromSeed(
                seedColor: const Color(0xFF8B5E34),
                brightness: Brightness.light,
                primary: const Color(0xFF0F766E),
                secondary: const Color(0xFF6366F1),
                surface: sepiaSurface,
              )
            : ColorScheme.fromSeed(
                seedColor: primaryTeal,
                brightness: Brightness.light,
                primary: primaryTeal,
                secondary: primaryIndigo,
                surface: Colors.white,
              );

    final scaffoldBg = isDark
        ? const Color(0xFF0F172A)
        : isSepia
            ? sepiaBg
            : const Color(0xFFF1F5F9);

    final baseTextColor = isDark
        ? const Color(0xFFF1F5F9)
        : isSepia
            ? sepiaText
            : const Color(0xFF0F172A);

    final double lineHeight = fontFamily == UrduFontFamily.alQalam ? 1.65 : 1.9;

    TextStyle urduStyle(double size, {FontWeight weight = FontWeight.normal}) {
      return TextStyle(
        fontFamily: fontFamily.familyName,
        fontSize: size * fontScale,
        height: lineHeight,
        fontWeight: weight,
        color: baseTextColor,
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      fontFamily: fontFamily.familyName,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? const Color(0xFF1E293B)
            : isSepia
                ? sepiaSurface
                : Colors.white,
        foregroundColor: baseTextColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: urduStyle(20, weight: FontWeight.bold),
      ),
      cardTheme: CardThemeData(
        color: isDark
            ? const Color(0xFF1E293B)
            : isSepia
                ? const Color(0xFFF9F1DE)
                : Colors.white,
        elevation: isDark ? 0 : 1.5,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : isSepia
                    ? const Color(0xFFE2D4B7)
                    : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF1E293B)
            : isSepia
                ? sepiaSurface
                : Colors.white,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            fontFamily: fontFamily.familyName,
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: TextTheme(
        headlineMedium: urduStyle(24, weight: FontWeight.bold),
        headlineSmall: urduStyle(20, weight: FontWeight.bold),
        titleLarge: urduStyle(19, weight: FontWeight.bold),
        titleMedium: urduStyle(17, weight: FontWeight.w600),
        bodyLarge: urduStyle(17),
        bodyMedium: urduStyle(15),
        bodySmall: urduStyle(13),
        labelLarge: urduStyle(15, weight: FontWeight.w600),
      ),
    );
  }
}
