import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_import.dart';

void main() {
  late AppDatabase db;
  final file = File('test/fixtures/routes_v1.json').readAsStringSync();

  setUp(
    () => db = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    ),
  );
  tearDown(() => db.close());

  Future<int> count(String where) async =>
      (await db
              .customSelect('SELECT COUNT(*) AS n FROM routes WHERE $where')
              .getSingle())
          .read<int>('n');

  test('no bundled file changes nothing', () async {
    final before = await count('is_sample = 1');

    expect(await importBundledRoutes(db, () async => null), isNull);
    expect(await count('is_sample = 1'), before);
    expect(await count('external_id IS NOT NULL'), 0);
  });

  test('bundled file is imported and unused samples are removed', () async {
    final sampleIds = [
      for (final row
          in await db
              .customSelect(
                'SELECT id FROM routes WHERE is_sample = 1 ORDER BY id',
              )
              .get())
        row.read<int>('id'),
    ];
    expect(sampleIds, isNotEmpty);
    await db.customStatement(
      "INSERT INTO tours (route_id, date, style) VALUES (?, '2026-01-01', "
      "'Vorstieg')",
      [sampleIds.first],
    );
    await db.customStatement('INSERT INTO watchlist (route_id) VALUES (?)', [
      sampleIds.last,
    ]);

    final result = await importBundledRoutes(db, () async => file);

    expect(result, isNotNull);
    expect(result!.inserted, greaterThan(0));
    expect(await count('external_id IS NOT NULL'), result.inserted);
    // Only the sample route with a tour survives; its watchlist entry is gone.
    expect(await count('is_sample = 1'), 1);
    expect(await count('id = ${sampleIds.first}'), 1);
    final watch = await db.customSelect('SELECT * FROM watchlist').get();
    expect(watch, isEmpty);
  });

  test('the same data version is imported only once', () async {
    await importBundledRoutes(db, () async => file);

    expect(await importBundledRoutes(db, () async => file), isNull);
  });
}
