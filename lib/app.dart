import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_controller.dart';
import 'data/repositories/repository_providers.dart';

class GipfelbuchApp extends ConsumerWidget {
  const GipfelbuchApp({this.locale, this.router, super.key});

  final Locale? locale;
  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts the import of a locally bundled route file, if there is one.
    ref.watch(bundledRouteImportProvider);
    final themeMode = ref.watch(themeModeProvider);
    final languageCode = ref.watch(settingsProvider).value?.languageCode;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      // Explicit [locale] (tests) wins over the saved language.
      locale: locale ?? (languageCode == null ? null : Locale(languageCode)),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router ?? AppRouter.router,
    );
  }
}
