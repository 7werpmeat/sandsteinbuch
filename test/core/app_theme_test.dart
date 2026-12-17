import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/core/theme/app_theme.dart';

void main() {
  test('theme text color pairs meet the 7:1 contrast target', () {
    final light = AppTheme.light.colorScheme;
    final dark = AppTheme.dark.colorScheme;

    _expectContrast(light.onSurface, light.surface);
    _expectContrast(light.onSurfaceVariant, light.surfaceContainer);
    _expectContrast(light.primary, light.surface);
    _expectContrast(light.secondary, light.surface);
    _expectContrast(light.onPrimary, light.primary);
    _expectContrast(light.onSecondary, light.secondary);
    _expectContrast(light.onPrimaryContainer, light.primaryContainer);
    _expectContrast(light.onSecondaryContainer, light.secondaryContainer);

    _expectContrast(dark.onSurface, AppTheme.dark.scaffoldBackgroundColor);
    _expectContrast(dark.onSurface, dark.surface);
    _expectContrast(dark.onSurfaceVariant, dark.surface);
    _expectContrast(dark.primary, AppTheme.dark.scaffoldBackgroundColor);
    _expectContrast(dark.secondary, AppTheme.dark.scaffoldBackgroundColor);
    _expectContrast(dark.onPrimary, dark.primary);
    _expectContrast(dark.onSecondary, dark.secondary);
    _expectContrast(dark.onPrimaryContainer, dark.primaryContainer);
    _expectContrast(dark.onSecondaryContainer, dark.secondaryContainer);
  });

  // P09-A1: every text color the UI uses, on every background it sits on
  // (page, card, tint pills), in light and dark mode.
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    test('$name: all text tokens reach 7:1 on all backgrounds', () {
      final c = theme.colorScheme;
      final backgrounds = {
        'page': theme.scaffoldBackgroundColor,
        'card': c.surfaceContainer,
        'surface': c.surface,
      };
      final texts = {
        'text': c.onSurface,
        'muted': c.onSurfaceVariant,
        'primary': c.primary,
        'accent': c.secondary,
        'error': c.error,
      };
      for (final MapEntry(key: bg, value: background) in backgrounds.entries) {
        for (final MapEntry(key: fg, value: color) in texts.entries) {
          _expectContrast(color, background, reason: '$fg on $bg');
        }
      }
      _expectContrast(
        c.onPrimaryContainer,
        c.primaryContainer,
        reason: 'grade pill',
      );
      _expectContrast(
        c.onSecondaryContainer,
        c.secondaryContainer,
        reason: 'style pill',
      );
      _expectContrast(c.onPrimary, c.primary, reason: 'filled button');
    });
  }

  test('theme text styles do not fall below 12 sp', () {
    final textTheme = AppTheme.light.textTheme;
    final fontSizes = [
      textTheme.displayLarge?.fontSize,
      textTheme.displayMedium?.fontSize,
      textTheme.displaySmall?.fontSize,
      textTheme.headlineLarge?.fontSize,
      textTheme.headlineMedium?.fontSize,
      textTheme.headlineSmall?.fontSize,
      textTheme.titleLarge?.fontSize,
      textTheme.titleMedium?.fontSize,
      textTheme.titleSmall?.fontSize,
      textTheme.bodyLarge?.fontSize,
      textTheme.bodyMedium?.fontSize,
      textTheme.bodySmall?.fontSize,
      textTheme.labelLarge?.fontSize,
      textTheme.labelMedium?.fontSize,
      textTheme.labelSmall?.fontSize,
    ];

    expect(fontSizes.whereType<double>().every((size) => size >= 12), isTrue);
  });
}

void _expectContrast(Color foreground, Color background, {String? reason}) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;

  expect(
    (lighter + 0.05) / (darker + 0.05),
    greaterThanOrEqualTo(7),
    reason: reason,
  );
}
