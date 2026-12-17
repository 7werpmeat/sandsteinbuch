import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';

void main() {
  testWidgets('year filter changes all four tabs consistently', (tester) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    // Seed: 2025-01-01, Beispielweg (III), Vorstieg, Beispielpartner.
    // Extra: 2024-06-03, Beispielriss (id 4, IV), Rotpunkt, no partner.
    await LocalTourRepository(database).create(
      Tour(
        id: 0,
        routeId: 4,
        date: DateTime(2024, 6, 3),
        style: TourStyle.rotpunkt,
        notes: '',
      ),
    );
    await _open(tester, database);

    await _pickYear(tester, '2025');
    expect(_tile('1', 'Touren'), findsOneWidget);
    await _tab(tester, 'Grade');
    expect(find.text('III'), findsWidgets);
    expect(find.text('IV'), findsNothing);
    await _tab(tester, 'Gebiete');
    expect(find.text('Beispielgebiet'), findsOneWidget);
    expect(find.text('Beispielgebiet Nord'), findsNothing);
    await _tab(tester, 'Partner');
    expect(find.text('Beispielpartner'), findsOneWidget);

    await _tab(tester, 'Übersicht');
    await _pickYear(tester, '2024');
    expect(_tile('1', 'Touren'), findsOneWidget);
    await _tab(tester, 'Grade');
    expect(find.text('IV'), findsWidgets);
    expect(find.text('III'), findsNothing);
    await _tab(tester, 'Gebiete');
    expect(find.text('Beispielgebiet Nord'), findsOneWidget);
    expect(find.text('Beispielgebiet'), findsNothing);
    await _tab(tester, 'Partner');
    expect(find.text('Noch keine Touren mit Partnern.'), findsOneWidget);

    await _tab(tester, 'Übersicht');
    await _pickYear(tester, 'Gesamt');
    expect(_tile('2', 'Touren'), findsOneWidget);
    expect(_tile('100 %', 'Vorstieg'), findsOneWidget);
  });

  testWidgets('empty log shows empty state on every tab', (tester) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await LocalTourRepository(database).delete(1);
    await _open(tester, database);

    for (final tab in ['Übersicht', 'Grade', 'Gebiete', 'Partner']) {
      await _tab(tester, tab);
      expect(find.text('Keine Touren im gewählten Zeitraum.'), findsOneWidget);
    }
  });
}

Future<void> _open(WidgetTester tester, AppDatabase database) async {
  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.bar_chart_outlined));
  await tester.pumpAndSettle();
}

Future<void> _pickYear(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const Key('stats-year-filter')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byKey(const Key('stats-tabs')),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _tile(String value, String label) => find.ancestor(
  of: find.text(value),
  matching: find.ancestor(of: find.text(label), matching: find.byType(Card)),
);
