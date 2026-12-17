import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/brand/logo_palette.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_settings_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

void main() {
  testWidgets('deleting a partner asks first and removes it on confirm', (
    tester,
  ) async {
    final database = await _openProfile(tester);

    await tester.tap(find.byKey(const ValueKey('partner-delete-1')));
    await tester.pumpAndSettle();
    expect(find.text('Partner löschen?'), findsOneWidget);
    expect(
      find.textContaining('Beispielpartner ist mit 1 Tour verknüpft.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(find.text('Beispielpartner · 1 Tour'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('partner-delete-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('partner-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Beispielpartner · 1 Tour'), findsNothing);
    expect(find.text('Noch keine Partner.'), findsOneWidget);
    expect(
      await database.customSelect('SELECT id FROM partners').get(),
      isEmpty,
    );
  });

  testWidgets('yearly goal is saved in the settings', (tester) async {
    final database = await _openProfile(tester);

    await _tapVisible(tester, find.text('Kein Ziel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('goal-field')), '20');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect((await LocalSettingsRepository(database).load()).yearlyGoal, 20);
    expect(find.text('20 Gipfel'), findsOneWidget);
  });

  testWidgets('invalid goal shows an error and is not saved', (tester) async {
    final database = await _openProfile(tester);

    await _tapVisible(tester, find.text('Kein Ziel'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('goal-field')), '1000');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bitte eine Zahl von 1 bis 999 eingeben.'),
      findsOneWidget,
    );
    expect((await LocalSettingsRepository(database).load()).yearlyGoal, isNull);
  });

  testWidgets('tapping a logo palette saves it', (tester) async {
    final database = await _openProfile(tester);

    await _tapVisible(tester, find.byKey(const ValueKey('logo-elbe')));

    expect(
      (await LocalSettingsRepository(database).load()).logoPalette,
      LogoPalette.elbe,
    );
  });

  testWidgets('switching the language to English changes the UI texts', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final database = await _openProfile(tester, locale: null);

    expect(find.text('Profil'), findsWidgets);
    await _tapVisible(
      tester,
      find.descendant(
        of: find.byKey(const Key('language-picker')),
        matching: find.text('English'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsWidgets);
    expect((await LocalSettingsRepository(database).load()).languageCode, 'en');
  });
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Settings sit below the partner section, so scroll them into view first.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).last,
    );
  } else {
    await tester.ensureVisible(finder);
  }
}

Future<AppDatabase> _openProfile(
  WidgetTester tester, {
  Locale? locale = const Locale('de'),
}) async {
  // Tall view so every settings row is on screen without scrolling.
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  final database = AppDatabase(
    seedSampleData: true,
    executor: NativeDatabase.memory(),
  );
  addTearDown(database.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: GipfelbuchApp(locale: locale, router: router),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  return database;
}
