import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/data/repositories/local_settings_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/home/presentation/start_widgets.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';

Future<AppDatabase> _openStart(
  WidgetTester tester, {
  bool removeSeed = false,
}) async {
  final database = AppDatabase(
    seedSampleData: true,
    executor: NativeDatabase.memory(),
  );
  addTearDown(database.close);
  if (removeSeed) await LocalTourRepository(database).delete(1);

  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  return database;
}

Future<void> _addTourToday(AppDatabase database) async {
  final route = (await LocalRouteRepository(database).getAllRoutes()).first;
  final now = DateTime.now();
  await LocalTourRepository(database).create(
    Tour(
      id: 0,
      routeId: route.id,
      date: now,
      style: TourStyle.rotpunkt,
      notes: '',
    ),
  );
}

void main() {
  testWidgets('empty log shows the checklist and hides all cards', (
    tester,
  ) async {
    await _openStart(tester, removeSeed: true);

    expect(find.byKey(const Key('start-checklist')), findsOneWidget);
    expect(find.text('Erste Tour eintragen'), findsOneWidget);
    expect(find.text('Namen setzen'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.text('Kletter-Tage'), findsNothing);
    expect(find.byKey(const Key('start-repeat-tour')), findsNothing);
  });

  testWidgets('checklist ticks name and goal', (tester) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await LocalTourRepository(database).delete(1);
    await LocalSettingsRepository(database).setDisplayName('Alex');
    await LocalSettingsRepository(database).setYearlyGoal(5);
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('action row shows create, again and watchlist', (tester) async {
    await _openStart(tester);
    expect(find.text('Tour eintragen'), findsOneWidget);
    expect(find.text('Nochmal'), findsOneWidget);
    expect(find.text('Merkliste (0)'), findsOneWidget);
  });

  testWidgets('anniversary card appears for a tour on this day last year', (
    tester,
  ) async {
    final database = await _openStart(tester);
    expect(find.byKey(const Key('start-anniversary')), findsNothing);
    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final now = DateTime.now();
    await tester.runAsync(
      () => LocalTourRepository(database).create(
        Tour(
          id: 0,
          routeId: route.id,
          date: DateTime(now.year - 1, now.month, now.day == 29 ? 28 : now.day),
          style: TourStyle.vorstieg,
          notes: '',
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (now.month == 2 && now.day == 29) return;
    expect(find.text('Heute vor einem Jahr'), findsOneWidget);
  });

  testWidgets('a tour this year updates figures, latest tour and new summits', (
    tester,
  ) async {
    final database = await _openStart(tester, removeSeed: true);
    await tester.runAsync(() => _addTourToday(database));
    await tester.pumpAndSettle();

    expect(find.text('Letzte Touren'), findsOneWidget);
    expect(find.text('Beispielweg'), findsOneWidget);
    expect(find.text('Kletter-Tage'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Beispielgipfel'), findsOneWidget);
  });

  testWidgets('start page fits tablet and desktop widths', (tester) async {
    for (final size in [const Size(820, 1180), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _openStart(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Letzte Touren'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('tour create action opens the form', (tester) async {
    await _openStart(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tour eintragen'));
    await tester.pumpAndSettle();

    expect(find.byType(BackButton), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Tour eintragen'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('yearly goal card shows progress against summits', (
    tester,
  ) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await LocalSettingsRepository(database).setYearlyGoal(4);
    await _addTourToday(database);
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1/4'), findsOneWidget);
    expect(tester.widget<GoalRing>(find.byType(GoalRing)).progress, 0.25);
  });

  testWidgets('without a goal the card offers to set one', (tester) async {
    await _openStart(tester);
    expect(find.text('Ziel setzen'), findsOneWidget);
  });

  testWidgets('again logs the latest tour once more for today', (tester) async {
    final database = await _openStart(tester);

    await tester.ensureVisible(find.byKey(const Key('start-repeat-tour')));
    await tester.tap(find.byKey(const Key('start-repeat-tour')));
    await tester.pumpAndSettle();

    final rows = await database
        .customSelect('SELECT route_id, style, date FROM tours ORDER BY id')
        .get();
    expect(rows, hasLength(2));
    expect(rows.last.read<int>('route_id'), 1);
    expect(rows.last.read<String>('style'), 'Vorstieg');
    final today = DateTime.now();
    expect(
      rows.last.read<String>('date'),
      '${today.year.toString().padLeft(4, '0')}-'
      '${today.month.toString().padLeft(2, '0')}-'
      '${today.day.toString().padLeft(2, '0')}',
    );
    final links = await database
        .customSelect('SELECT * FROM tour_partners WHERE tour_id = 2')
        .get();
    expect(links, hasLength(1));
    expect(find.text('Tour mit heutigem Datum eingetragen.'), findsOneWidget);
  });

  testWidgets('greeting uses the saved name', (tester) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await LocalSettingsRepository(database).setDisplayName('Alex');
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hallo, Alex'), findsOneWidget);
  });
}
