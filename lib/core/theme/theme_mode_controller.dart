import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/repository_providers.dart';
import '../../features/profile/domain/app_settings.dart';

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// Theme choice, persisted in the local settings table (P05-A1).
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final theme = ref.watch(settingsProvider).value?.theme;
    return switch (theme) {
      AppThemeChoice.light => ThemeMode.light,
      AppThemeChoice.dark => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).setTheme(switch (mode) {
      ThemeMode.light => AppThemeChoice.light,
      ThemeMode.dark => AppThemeChoice.dark,
      ThemeMode.system => AppThemeChoice.system,
    });
  }
}
