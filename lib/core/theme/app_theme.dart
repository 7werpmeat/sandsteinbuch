import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color lightBackground = Color(0xFFF3EFE8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0E1511);
  static const Color lightMutedText = Color(0xFF37433A);
  static const Color lightBorder = Color(0xFF6E7C71);
  static const Color lightPrimary = Color(0xFF1E5631);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightAccent = Color(0xFF7A3E12);
  static const Color lightPrimaryTint = Color(0xFFD3E7D9);
  static const Color lightAccentTint = Color(0xFFF0DCC8);

  // Decorative card edge only; interactive outlines keep the stronger border colors.
  static const Color lightCardBorder = Color(0xFFE2DCD0);
  static const Color darkCardBorder = Color(0xFF2E3A31);

  static const Color darkBackground = Color(0xFF0B0F0C);
  static const Color darkSurface = Color(0xFF171E19);
  static const Color darkText = Color(0xFFF4F7F2);
  static const Color darkMutedText = Color(0xFFC8D1C9);
  static const Color darkBorder = Color(0xFF6A786D);
  static const Color darkPrimary = Color(0xFF7FD49A);
  static const Color darkOnPrimary = Color(0xFF05140B);
  static const Color darkAccent = Color(0xFFF0B880);
  static const Color darkPrimaryTint = Color(0xFF1F4630);
  static const Color darkAccentTint = Color(0xFF4A3320);

  static final ThemeData light = _buildTheme(
    brightness: Brightness.light,
    background: lightBackground,
    surface: lightSurface,
    text: lightText,
    mutedText: lightMutedText,
    border: lightBorder,
    primary: lightPrimary,
    onPrimary: lightOnPrimary,
    accent: lightAccent,
    primaryTint: lightPrimaryTint,
    accentTint: lightAccentTint,
    cardBorder: lightCardBorder,
    error: const Color(0xFF7A0000),
  );

  static final ThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    background: darkBackground,
    surface: darkSurface,
    text: darkText,
    mutedText: darkMutedText,
    border: darkBorder,
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    accent: darkAccent,
    primaryTint: darkPrimaryTint,
    accentTint: darkAccentTint,
    cardBorder: darkCardBorder,
    error: const Color(0xFFFFB4AB),
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color mutedText,
    required Color border,
    required Color primary,
    required Color onPrimary,
    required Color accent,
    required Color primaryTint,
    required Color accentTint,
    required Color cardBorder,
    required Color error,
  }) {
    final apple = {
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }.contains(defaultTargetPlatform);
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: brightness == Brightness.light
          ? lightOnPrimary
          : const Color(0xFF201104),
      error: error,
      onError: brightness == Brightness.light
          ? lightOnPrimary
          : const Color(0xFF690005),
      surface: brightness == Brightness.light ? background : surface,
      onSurface: text,
      surfaceContainerLowest: background,
      surfaceContainer: surface,
      surfaceContainerHighest: surface,
      onSurfaceVariant: mutedText,
      outline: border,
      primaryContainer: primaryTint,
      onPrimaryContainer: text,
      secondaryContainer: accentTint,
      onSecondaryContainer: text,
    );
    final baseTextTheme = ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      useMaterial3: true,
    ).textTheme;

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: border,
      textTheme: baseTextTheme.copyWith(
        labelSmall: baseTextTheme.labelSmall?.copyWith(fontSize: 12),
      ),
      // No Android ripple on Apple platforms.
      splashFactory: apple ? NoSplash.splashFactory : null,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.headlineSmall?.copyWith(
          color: text,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cardBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        labelStyle: TextStyle(color: text, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primaryTint,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: text, fontSize: 12),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: primaryTint,
      ),
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
