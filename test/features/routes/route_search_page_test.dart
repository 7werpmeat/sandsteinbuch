import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/routes/domain/saxon_grade.dart';

void main() {
  testWidgets('search text narrows the list and shows an empty state', (
    tester,
  ) async {
    await _openSearch(tester);
    expect(find.text('Beispieldach'), findsOneWidget); // first by name

    await tester.enterText(find.byKey(const Key('route-search-field')), 'riss');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Beispielriss'), findsOneWidget);
    expect(find.text('Beispielkante'), findsNothing);
    expect(find.text('Beispiel'), findsOneWidget); // sample badge

    await tester.enterText(find.byKey(const Key('route-search-field')), 'xyz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Keine Wege gefunden.'), findsOneWidget);
  });

  testWidgets('area and grade filters combine', (tester) async {
    await _openSearch(tester);

    await tester.tap(find.byKey(const Key('route-area-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beispielgebiet Süd').last);
    await tester.pumpAndSettle();
    expect(find.text('Beispieldach'), findsOneWidget);
    expect(find.text('Beispielkante'), findsNothing);

    await _setGradeRange(tester, 'VIIb', 'XIIc');
    expect(find.text('Grad VIIb–XIIc'), findsOneWidget);
    expect(find.text('Beispieldach'), findsNothing); // VIIa
    expect(find.text('Beispielquergang'), findsOneWidget); // VIIb
    expect(find.text('Beispielpfeiler'), findsOneWidget); // VIIc

    await _setGradeRange(tester, 'VIIb', 'VIIb');
    expect(find.text('Beispielquergang'), findsOneWidget);
    expect(find.text('Beispielpfeiler'), findsNothing);
  });

  testWidgets('climbed marker and not-climbed filter use own tours', (
    tester,
  ) async {
    await _openSearch(tester);
    await tester.enterText(
      find.byKey(const Key('route-search-field')),
      'beispielweg',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('1× geklettert'), findsOneWidget);

    await tester.tap(find.byKey(const Key('route-not-climbed')));
    await tester.pumpAndSettle();
    expect(find.text('Beispielweg'), findsNothing);
    expect(find.text('Keine Wege gefunden.'), findsOneWidget);
  });

  testWidgets('watchlist filter shows only starred routes', (tester) async {
    final database = await _openSearch(tester);
    await LocalRouteRepository(database).setWatched(4, watched: true);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('route-watchlist-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Beispielriss'), findsOneWidget);
    expect(find.text('Beispieldach'), findsNothing);
  });

  testWidgets('tapping a result opens the route detail', (tester) async {
    await _openSearch(tester);
    await tester.enterText(find.byKey(const Key('route-search-field')), 'riss');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beispielriss'));
    await tester.pumpAndSettle();

    expect(find.text('Wegedetail'), findsOneWidget);
  });
}

Future<AppDatabase> _openSearch(WidgetTester tester) async {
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
  await tester.tap(find.byIcon(Icons.search));
  await tester.pumpAndSettle();
  return database;
}

Future<void> _setGradeRange(WidgetTester tester, String from, String to) async {
  await tester.tap(find.byKey(const Key('route-grade-filter')));
  await tester.pumpAndSettle();
  final slider = tester.widget<RangeSlider>(
    find.byKey(const Key('route-grade-slider')),
  );
  slider.onChanged!(
    RangeValues(
      SaxonGrade.parse(from).rank.toDouble(),
      SaxonGrade.parse(to).rank.toDouble(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Fertig'));
  await tester.pumpAndSettle();
}
