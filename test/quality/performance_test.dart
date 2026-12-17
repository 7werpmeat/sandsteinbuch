import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/stats/domain/stats_calculator.dart';

/// P09: 2000 tours load, render and scroll without long frames.
/// Measured wall-clock times are printed; bounds are generous so slow CI
/// machines do not flake, but an O(n²) regression would still fail.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<AppDatabase> seed(WidgetTester tester) async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await tester.runAsync(() async {
      await database.transaction(() async {
        for (var i = 0; i < 2000; i++) {
          final date = DateTime(2020 + i % 6, 1 + i % 12, 1 + i % 28);
          final iso =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-'
              '${date.day.toString().padLeft(2, '0')}';
          final id = await database.customInsert(
            'INSERT INTO tours (route_id, date, style, notes) '
            "VALUES (?, ?, 'Vorstieg', '')",
            variables: [Variable.withInt(1 + i % 14), Variable.withString(iso)],
          );
          if (i.isEven) {
            await database.customStatement(
              'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, 1)',
              [id],
            );
          }
        }
      });
    });
    return database;
  }

  testWidgets('tour book with 2000 tours builds and scrolls quickly', (
    tester,
  ) async {
    final database = await seed(tester);
    final query = Stopwatch()..start();
    final entries = await tester.runAsync(
      () => LocalTourRepository(database).watchAll().first,
    );
    query.stop();
    expect(entries, hasLength(2001));

    final stats = Stopwatch()..start();
    StatsCalculator(entries!).forYear(null);
    stats.stop();

    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    final open = Stopwatch()..start();
    await tester.tap(find.byIcon(Icons.book_outlined));
    await tester.pumpAndSettle();
    open.stop();

    final scroll = Stopwatch()..start();
    for (var i = 0; i < 10; i++) {
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, -2000),
        4000,
      );
      await tester.pumpAndSettle();
    }
    scroll.stop();
    expect(tester.takeException(), isNull);

    debugPrint(
      'PERF 2000 tours: query ${query.elapsedMilliseconds} ms, '
      'stats ${stats.elapsedMilliseconds} ms, '
      'open tour book ${open.elapsedMilliseconds} ms, '
      '10 flings ${scroll.elapsedMilliseconds} ms',
    );
    expect(query.elapsedMilliseconds, lessThan(3000));
    expect(stats.elapsedMilliseconds, lessThan(1000));
    expect(open.elapsedMilliseconds, lessThan(3000));
    expect(scroll.elapsedMilliseconds, lessThan(15000));
  });
}
