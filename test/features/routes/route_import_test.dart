import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_import.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/routes/domain/route_import_formats.dart';
import 'package:gipfelbuch/features/routes/domain/route_importer.dart';
import 'package:gipfelbuch/features/routes/domain/route_search_query.dart';

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

/// Full route table including the import columns, for before/after checks.
Future<List<Map<String, dynamic>>> dumpRoutes(AppDatabase db) async => [
  for (final row
      in await db.customSelect('SELECT * FROM routes ORDER BY id').get())
    row.data,
];

Future<List<Map<String, dynamic>>> dumpSources(AppDatabase db) async => [
  for (final row
      in await db.customSelect('SELECT * FROM route_sources ORDER BY id').get())
    row.data,
];

String dumpBatch(RouteImportBatch batch) => [
  '${batch.source.name}|${batch.source.dataVersion}|${batch.source.license}',
  for (final route in batch.routes)
    '${route.externalId}|${route.name}|${route.summit}|${route.area}|'
        '${route.grade}|${route.description}|${route.deleted}',
].join('\n');

void main() {
  late AppDatabase database;
  late LocalRouteRepository routes;

  setUp(() {
    database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    routes = LocalRouteRepository(database);
  });
  tearDown(() => database.close());

  Future<RouteImportResult> importText(
    RouteImporter importer,
    String text, {
    DateTime? now,
  }) async {
    return applyRouteImport(
      database,
      importer.parse(text),
      now: now ?? DateTime(2026, 11, 10),
    );
  }

  Future<int> count(String sql) async =>
      (await database.customSelect(sql).getSingle()).read<int>('c');

  test('first import inserts five routes and stores the source', () async {
    final result = await importText(
      const JsonRouteImporter(),
      fixture('routes_v1.json'),
    );

    expect(result.inserted, 5);
    expect(result.updated, 0);
    expect(result.deleted, 0);
    expect(result.unchanged, 0);
    expect(
      await count(
        'SELECT COUNT(*) AS c FROM routes WHERE external_id IS NOT NULL',
      ),
      5,
    );
    expect(await count('SELECT COUNT(*) AS c FROM route_sources'), 1);
  });

  test(
    're-import applies change, soft delete and new route in one pass',
    () async {
      await importText(const JsonRouteImporter(), fixture('routes_v1.json'));

      final result = await importText(
        const JsonRouteImporter(),
        fixture('routes_v1_update.json'),
      );

      expect(result.inserted, 1);
      expect(result.updated, 1);
      expect(result.deleted, 1);
      expect(result.unchanged, 3);
      final changed = await routes.search(
        const RouteSearchQuery(text: 'Testkante'),
      );
      expect(changed.single.grade, 'IV');
      final deleted = await database
          .customSelect(
            "SELECT is_deleted FROM routes WHERE external_id = 'TST-0002'",
          )
          .getSingle();
      expect(deleted.read<int>('is_deleted'), 1);
      expect(
        await count(
          'SELECT COUNT(*) AS c FROM routes WHERE is_deleted = 0 AND external_id IS NOT NULL',
        ),
        5,
      );
    },
  );

  test('identical re-import reports every route as unchanged', () async {
    await importText(const JsonRouteImporter(), fixture('routes_v1.json'));
    final before = await dumpRoutes(database);

    final result = await importText(
      const JsonRouteImporter(),
      fixture('routes_v1.json'),
    );

    expect(result.inserted, 0);
    expect(result.updated, 0);
    expect(result.deleted, 0);
    expect(result.unchanged, 5);
    expect(await dumpRoutes(database), before);
  });

  test('deleted route leaves search but stays visible for its tours', () async {
    await importText(const JsonRouteImporter(), fixture('routes_v1.json'));
    final withdrawn = (await routes.search(
      const RouteSearchQuery(text: 'Testriss'),
    )).single;
    final tours = LocalTourRepository(database);
    await tours.create(
      Tour(
        id: 0,
        routeId: withdrawn.id,
        date: DateTime(2026, 3, 4),
        style: TourStyle.vorstieg,
        notes: 'Tour auf später gelöschtem Weg',
      ),
    );

    await importText(
      const JsonRouteImporter(),
      fixture('routes_v1_update.json'),
    );

    expect(
      await routes.search(const RouteSearchQuery(text: 'Testriss')),
      isEmpty,
    );
    expect(
      (await routes.getAllRoutes()).map((route) => route.name),
      isNot(contains('Testriss')),
    );
    expect((await routes.getRouteById(withdrawn.id))!.name, 'Testriss');
    final entries = await tours.watchAll().first;
    final entry = entries.singleWhere(
      (entry) => entry.tour.notes == 'Tour auf später gelöschtem Weg',
    );
    expect(entry.route.id, withdrawn.id);
    expect(entry.route.name, 'Testriss');
  });

  test('areas and grades ignore deleted routes', () async {
    String singleRoute({required bool deleted}) => jsonEncode({
      'format': 'gipfelbuch-routes',
      'version': 1,
      'source': {
        'name': 'Testquelle',
        'dataVersion': '2026-03',
        'license': 'Testlizenz (erfunden)',
      },
      'routes': [
        {
          'externalId': 'TST-0900',
          'name': 'Testeinzel',
          'summit': 'Testeinzelturm',
          'area': 'Testgebiet Einzel',
          'grade': 'IXc',
          'description': '',
          'deleted': deleted,
        },
      ],
    });

    await importText(const JsonRouteImporter(), singleRoute(deleted: false));
    expect(await routes.areas(), contains('Testgebiet Einzel'));
    expect(await routes.grades(), contains('IXc'));

    await importText(const JsonRouteImporter(), singleRoute(deleted: true));
    expect(await routes.areas(), isNot(contains('Testgebiet Einzel')));
    expect(await routes.grades(), isNot(contains('IXc')));
  });

  test('deleted route unknown locally is skipped, not created', () async {
    final text = jsonEncode({
      'format': 'gipfelbuch-routes',
      'version': 1,
      'source': {
        'name': 'Testquelle',
        'dataVersion': '2026-03',
        'license': 'Testlizenz (erfunden)',
      },
      'routes': [
        {
          'externalId': 'TST-0950',
          'name': 'Testgeloescht',
          'summit': 'Testturm',
          'area': 'Testgebiet Geloescht',
          'grade': 'III',
          'description': '',
          'deleted': true,
        },
      ],
    });

    final result = await importText(const JsonRouteImporter(), text);

    expect(result.skipped, 1);
    expect(result.inserted, 0);
    expect(result.deleted, 0);
    expect(
      await count(
        "SELECT COUNT(*) AS c FROM routes WHERE external_id = 'TST-0950'",
      ),
      0,
    );
  });

  test('JSON and CSV files produce the same batch', () {
    final json = const JsonRouteImporter().parse(fixture('routes_v1.json'));
    final csv = const CsvRouteImporter().parse(fixture('routes_v1.csv'));

    expect(json.issues, isEmpty);
    expect(csv.issues, isEmpty);
    expect(dumpBatch(csv), dumpBatch(json));
    expect(json.routes.last.description, 'Mit "Anführungszeichen" erfunden.');
    expect(csv.routes.first.description, 'Erfundener Testweg, mit Komma.');
  });

  test(
    'broken CSV reports every bad row with its line and writes nothing',
    () async {
      await importText(const JsonRouteImporter(), fixture('routes_v1.json'));
      final routesBefore = await dumpRoutes(database);
      final sourcesBefore = await dumpSources(database);

      final batch = const CsvRouteImporter().parse(
        fixture('routes_broken.csv'),
      );
      expect(batch.issues.map((issue) => issue.line), [6, 7, 8, 9]);
      expect(batch.routes.map((route) => route.externalId), ['TST-0001']);

      await expectLater(
        applyRouteImport(database, batch),
        throwsA(
          isA<RouteImportException>().having(
            (error) => error.issues.map((issue) => issue.line).toList(),
            'issue lines',
            [6, 7, 8, 9],
          ),
        ),
      );
      expect(await dumpRoutes(database), routesBefore);
      expect(await dumpSources(database), sourcesBefore);
    },
  );

  test('foreign format or version is reported as file-level issue', () async {
    final text = jsonEncode({
      'format': 'andere-app',
      'version': 2,
      'source': {'name': 'Testquelle', 'dataVersion': '1', 'license': 'x'},
      'routes': <Object>[],
    });
    final batch = const JsonRouteImporter().parse(text);

    expect(batch.issues.map((issue) => issue.line), [0, 0]);
    expect(batch.issues.first.message, contains('gipfelbuch-routes'));
    expect(batch.issues.last.message, contains('Version 2'));
    await expectLater(
      applyRouteImport(database, batch),
      throwsA(isA<RouteImportException>()),
    );
    expect(await count('SELECT COUNT(*) AS c FROM routes'), 14);
  });

  test('source is stored per name and loadRouteSources returns it', () async {
    await importText(
      const JsonRouteImporter(),
      fixture('routes_v1.json'),
      now: DateTime(2026, 11, 10),
    );
    final first = await loadRouteSources(database);
    expect(first.single.name, 'Testquelle');
    expect(first.single.dataVersion, '2026-01');
    expect(first.single.license, 'Testlizenz (erfunden)');

    await importText(
      const JsonRouteImporter(),
      fixture('routes_v1_update.json'),
      now: DateTime(2026, 12, 1),
    );
    final updated = await loadRouteSources(database);
    expect(updated, hasLength(1));
    expect(updated.single.dataVersion, '2026-02');
    final importedOn = await database
        .customSelect('SELECT imported_on FROM route_sources')
        .getSingle();
    expect(importedOn.read<String>('imported_on'), '2026-12-01');
  });

  test('each row is validated: grade, deleted, required fields', () {
    final batch = const CsvRouteImporter().parse('''
#source=Testquelle
#dataVersion=2026-01
#license=Testlizenz (erfunden)
externalId,name,summit,area,grade,pitches,description,deleted
TST-0101,Testa,Testturm,Testgebiet,XYZ,2.5,,false
TST-0102,Testb,Testturm,Testgebiet,III,1,,vielleicht
TST-0103,Testc,Testturm,Testgebiet,III,1,,false,zu viel
,Testd,Testturm,Testgebiet,III,1,,false
TST-0105,Teste,Testturm,Testgebiet,III,1,,false
''');

    expect(batch.issues.map((issue) => issue.line), [5, 6, 7, 8]);
    expect(batch.routes.map((route) => route.externalId), ['TST-0105']);
  });

  test('unreadable input and missing metadata become issues, never throws', () {
    final broken = const JsonRouteImporter().parse('{nicht json');
    expect(broken.issues.single.line, 0);
    expect(broken.routes, isEmpty);

    final noLicense = const CsvRouteImporter().parse(
      fixture('routes_v1.csv').replaceFirst(RegExp(r'#license=.*\n'), ''),
    );
    expect(noLicense.issues.single.line, 0);
    expect(noLicense.issues.single.message, contains('license'));
    expect(noLicense.routes, hasLength(5));
  });
}
