import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

void main() {
  testWidgets('detail shows facts, topo placeholder and own ascents', (
    tester,
  ) async {
    await _open(tester, '/routes/1');

    expect(find.text('Beispielweg'), findsOneWidget);
    expect(find.text('Synthetischer Beispieldatensatz.'), findsOneWidget);
    expect(find.byKey(const Key('route-topo-placeholder')), findsOneWidget);
    expect(find.text('1 eigene Begehung'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const ValueKey('route-tour-1')));
    expect(find.byKey(const ValueKey('route-tour-1')), findsOneWidget);
  });

  testWidgets('route without tours shows zero ascents', (tester) async {
    await _open(tester, '/routes/2');

    expect(find.text('Beispielkante'), findsOneWidget);
    expect(find.text('Noch keine eigene Begehung'), findsOneWidget);
    expect(find.text('Meine Begehungen'), findsNothing);
  });

  testWidgets('log tour preselects the route and counts the new ascent', (
    tester,
  ) async {
    final database = await _open(tester, '/routes/1');

    await _scrollTo(tester, find.byKey(const Key('route-log-tour')));
    await tester.tap(find.byKey(const Key('route-log-tour')));
    await tester.pumpAndSettle();
    expect(find.text('Beispielweg · Beispielgipfel'), findsOneWidget);

    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    final rows = await database
        .customSelect('SELECT route_id FROM tours ORDER BY id')
        .get();
    expect([for (final r in rows) r.read<int>('route_id')], [1, 1]);
    expect(find.text('2 eigene Begehungen'), findsOneWidget);
  });

  testWidgets('watchlist button toggles the route', (tester) async {
    final database = await _open(tester, '/routes/2');

    await _scrollTo(tester, find.byKey(const Key('route-watchlist-toggle')));
    await tester.tap(find.byKey(const Key('route-watchlist-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Von der Merkliste nehmen'), findsOneWidget);
    var rows = await database.customSelect('SELECT * FROM watchlist').get();
    expect([for (final r in rows) r.read<int>('route_id')], [2]);

    await tester.tap(find.byKey(const Key('route-watchlist-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Auf die Merkliste'), findsOneWidget);
    rows = await database.customSelect('SELECT * FROM watchlist').get();
    expect(rows, isEmpty);
  });

  testWidgets('unknown route id shows not found', (tester) async {
    await _open(tester, '/routes/9999');
    expect(find.text('Dieser Weg wurde nicht gefunden.'), findsOneWidget);
  });

  testWidgets('invalid preselected route id falls back to no route', (
    tester,
  ) async {
    await _open(tester, '/tours/new?routeId=9999');
    expect(find.text('Tour eintragen'), findsOneWidget);
    expect(find.text('Beispielweg · Beispielgipfel'), findsNothing);
  });
}

Future<AppDatabase> _open(WidgetTester tester, String location) async {
  final database = AppDatabase(
    seedSampleData: true,
    executor: NativeDatabase.memory(),
  );
  addTearDown(database.close);
  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push(location));
  await tester.pumpAndSettle();
  return database;
}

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
