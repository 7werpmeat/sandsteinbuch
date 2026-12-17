import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_backup_repository.dart';
import 'package:gipfelbuch/features/backup/domain/backup_data.dart';
import 'package:gipfelbuch/features/log/domain/partner.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/domain/tour_book_entry.dart';
import 'package:gipfelbuch/features/routes/domain/climbing_route.dart';

AppDatabase openDatabase() {
  return AppDatabase(seedSampleData: true, executor: NativeDatabase.memory());
}

Future<Map<String, int>> rowCounts(AppDatabase db) async {
  final counts = <String, int>{};
  for (final table in const [
    'routes',
    'tours',
    'partners',
    'tour_partners',
    'watchlist',
  ]) {
    final row = await db
        .customSelect('SELECT COUNT(*) AS c FROM $table')
        .getSingle();
    counts[table] = row.read<int>('c');
  }
  return counts;
}

/// Id-independent content of the database, sorted.
Future<List<String>> normalForm(AppDatabase db) async {
  final lines = <String>[];
  final routes = await db
      .customSelect(
        'SELECT name, summit, area, grade, description, is_sample '
        'FROM routes',
      )
      .get();
  for (final r in routes) {
    lines.add(
      'route|${r.read<String>('name')}|${r.read<String>('summit')}|'
      '${r.read<String>('area')}|${r.read<String>('grade')}|'
      '${r.read<String>('description')}|'
      '${r.read<int>('is_sample')}',
    );
  }
  final partners = await db.customSelect('SELECT name FROM partners').get();
  for (final p in partners) {
    lines.add('partner|${p.read<String>('name')}');
  }

  final partnersByTour = <int, List<String>>{};
  final tourPartners = await db
      .customSelect(
        'SELECT tp.tour_id, p.name FROM tour_partners tp '
        'JOIN partners p ON p.id = tp.partner_id',
      )
      .get();
  for (final row in tourPartners) {
    partnersByTour
        .putIfAbsent(row.read<int>('tour_id'), () => [])
        .add(row.read<String>('name'));
  }

  final tours = await db
      .customSelect(
        'SELECT t.id, r.name, r.summit, r.area, t.date, t.style, t.notes '
        'FROM tours t JOIN routes r ON r.id = t.route_id',
      )
      .get();
  for (final t in tours) {
    final names = (partnersByTour[t.read<int>('id')] ?? const [])..sort();
    lines.add(
      'tour|${t.read<String>('name')}|${t.read<String>('summit')}|'
      '${t.read<String>('area')}|${t.read<String>('date')}|'
      '${t.read<String>('style')}|${t.read<String>('notes')}|'
      '${names.join(';')}',
    );
  }

  final watch = await db
      .customSelect(
        'SELECT r.name, r.summit, r.area FROM watchlist w '
        'JOIN routes r ON r.id = w.route_id',
      )
      .get();
  for (final w in watch) {
    lines.add(
      'watch|${w.read<String>('name')}|${w.read<String>('summit')}|'
      '${w.read<String>('area')}',
    );
  }
  return lines..sort();
}

/// Adds data on top of the seed: a route, two partners, two tours, watchlist.
Future<void> seedExtraData(AppDatabase db) async {
  final routeId = await db.customInsert(
    '''
    INSERT INTO routes
      (name, summit, area, grade, description, is_sample)
    VALUES (?, ?, ?, ?, ?, 0)
    ''',
    variables: [
      Variable.withString('Neuweg, lang'),
      Variable.withString('Gipfel "Nord"'),
      Variable.withString('Beispielgebiet Nord'),
      Variable.withString('VIIa'),
      Variable.withString('Erfundene Beschreibung'),
    ],
  );
  final annaId = await db.customInsert(
    'INSERT INTO partners (name) VALUES (?)',
    variables: [Variable.withString('Anna Müller')],
  );
  final benId = await db.customInsert(
    'INSERT INTO partners (name) VALUES (?)',
    variables: [Variable.withString('Ben')],
  );
  final tourA = await db.customInsert(
    '''
    INSERT INTO tours (route_id, date, style, notes)
    VALUES (?, '2026-06-01', 'Rotpunkt', ?)
    ''',
    variables: [
      Variable.withInt(routeId),
      Variable.withString('Zeile1\nZeile2, "Zitat"'),
    ],
  );
  await db.customStatement(
    'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, ?)',
    [tourA, annaId],
  );
  await db.customStatement(
    'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, ?)',
    [tourA, benId],
  );
  final tourB = await db.customInsert('''
    INSERT INTO tours (route_id, date, style, notes)
    VALUES (1, '2025-05-05', 'Nachstieg', '')
    ''');
  await db.customStatement(
    'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, 1)',
    [tourB],
  );
  await db.customStatement('INSERT INTO watchlist (route_id) VALUES (?)', [
    routeId,
  ]);
  await db.customStatement('INSERT INTO watchlist (route_id) VALUES (1)');
}

Map<String, Object?> validDocument() => {
  'format': 'gipfelbuch-export',
  'version': 1,
  'exportedOn': '2025-06-01',
  'routes': [
    {
      'id': 1,
      'name': 'Weg',
      'summit': 'Gipfel',
      'area': 'Gebiet',
      'grade': 'III',
      'description': '',
      'isSample': false,
    },
  ],
  'partners': [
    {'id': 1, 'name': 'Anna'},
  ],
  'tours': [
    {
      'id': 1,
      'routeId': 1,
      'date': '2025-06-01',
      'style': 'Vorstieg',
      'notes': '',
      'partnerIds': [1],
    },
  ],
  'watchlist': [1],
};

/// Serialises a document by hand, so invalid documents can be built.
String rawJson(Map<String, Object?> document) {
  return const JsonEncoder.withIndent('  ').convert(document);
}

void main() {
  // Each test opens its own in-memory database; no shared executor.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('round trip (P07-A1)', () {
    test(
      'export, import into empty database, export again: same content',
      () async {
        final source = openDatabase();
        addTearDown(source.close);
        await seedExtraData(source);
        final sourceRepo = LocalBackupRepository(source);

        final json = encodeBackupJson(await sourceRepo.exportData());

        final target = openDatabase();
        addTearDown(target.close);
        for (final table in const [
          'tour_partners',
          'tours',
          'partners',
          'watchlist',
          'routes',
        ]) {
          await target.customStatement('DELETE FROM $table');
        }
        final targetRepo = LocalBackupRepository(target);
        await targetRepo.importData(decodeBackupJson(json));

        expect(await normalForm(target), await normalForm(source));
        expect(await rowCounts(target), await rowCounts(source));
      },
    );
  });

  group('validation (P07-A2)', () {
    Future<void> expectRejected(
      String text,
      BackupError code, {
      AppDatabase? db,
    }) async {
      final database = db ?? openDatabase();
      addTearDown(database.close);
      final before = await rowCounts(database);
      expect(
        () => decodeBackupJson(text),
        throwsA(
          isA<BackupFormatException>().having((e) => e.code, 'code', code),
        ),
      );
      expect(await rowCounts(database), before);
    }

    test('broken JSON -> notJson', () async {
      await expectRejected('{ kaputt', BackupError.notJson);
    });

    test('foreign format -> wrongFormat', () async {
      final doc = validDocument()..['format'] = 'andere-app';
      await expectRejected(rawJson(doc), BackupError.wrongFormat);
    });

    test('version 2 -> unsupportedVersion', () async {
      final doc = validDocument()..['version'] = 2;
      await expectRejected(rawJson(doc), BackupError.unsupportedVersion);
    });

    test('missing field -> invalidField', () async {
      final doc = validDocument();
      (doc['routes'] as List).first.remove('grade');
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('wrong type -> invalidField', () async {
      final doc = validDocument();
      (doc['routes'] as List).first['grade'] = 1;
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('legacy pitches field is ignored, any value', () async {
      final doc = validDocument();
      (doc['routes'] as List).first['pitches'] = 0;
      final db = openDatabase();
      addTearDown(db.close);
      final before = await rowCounts(db);
      await LocalBackupRepository(db)
          .importData(decodeBackupJson(rawJson(doc)));
      expect((await rowCounts(db))['routes'], before['routes']! + 1);
    });

    test('future tour date -> invalidField', () async {
      final doc = validDocument();
      (doc['tours'] as List).first['date'] = '2999-01-01';
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('impossible date 2025-02-30 -> invalidField', () async {
      final doc = validDocument();
      (doc['tours'] as List).first['date'] = '2025-02-30';
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('unknown style -> invalidField', () async {
      final doc = validDocument();
      (doc['tours'] as List).first['style'] = 'Solo';
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('notes over 1000 characters -> invalidField', () async {
      final doc = validDocument();
      (doc['tours'] as List).first['notes'] = 'x' * 1001;
      await expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('broken tour route reference -> brokenReference', () async {
      final doc = validDocument();
      (doc['tours'] as List).first['routeId'] = 99;
      await expectRejected(rawJson(doc), BackupError.brokenReference);
    });

    test('broken watchlist reference -> brokenReference', () async {
      final doc = validDocument()..['watchlist'] = [99];
      await expectRejected(rawJson(doc), BackupError.brokenReference);
    });

    test('error while writing rolls back the whole import', () async {
      final db = openDatabase();
      addTearDown(db.close);
      final repo = LocalBackupRepository(db);
      final before = await rowCounts(db);
      final data = BackupData(
        exportedOn: DateTime(2025, 6, 1),
        routes: const [
          BackupRoute(
            id: 1,
            name: 'Gueltig',
            externalId: 'DUP-1',
            summit: 'Gipfel',
            area: 'Gebiet',
            grade: 'III',
            description: '',
            isSample: false,
          ),
          BackupRoute(
            id: 2,
            name: 'Kaputt',
            externalId: 'EXT-2',
            summit: 'Gipfel',
            area: 'Gebiet',
            grade: 'III',
            description: '',
            isSample: false,
          ),
        ],
        partners: const [BackupPartner(id: 1, name: 'Anna')],
        tours: const [],
        watchlist: const [],
      );

      // A test-only trigger makes the second route insert fail mid-import.
      await db.customStatement(
        "CREATE TRIGGER fail_insert BEFORE INSERT ON routes "
        "WHEN NEW.name = 'Kaputt' BEGIN SELECT RAISE(ABORT, 'forced'); END",
      );
      await expectLater(repo.importData(data), throwsA(anything));
      expect(await rowCounts(db), before);
    });
  });

  group('duplicates and preview (P07-A3)', () {
    test(
      'importing the same export twice adds nothing the second time',
      () async {
        final source = openDatabase();
        addTearDown(source.close);
        await seedExtraData(source);
        final json = encodeBackupJson(
          await LocalBackupRepository(source).exportData(),
        );
        final data = decodeBackupJson(json);

        final target = openDatabase();
        addTearDown(target.close);
        final repo = LocalBackupRepository(target);
        await repo.importData(data);
        final after1 = await rowCounts(target);
        final second = await repo.importData(data);

        expect(second.newRoutes, 0);
        expect(second.newPartners, 0);
        expect(second.newTours, 0);
        expect(second.duplicateTours, data.tours.length);
        expect(await rowCounts(target), after1);
      },
    );

    test('preview writes nothing and matches the following import', () async {
      final source = openDatabase();
      addTearDown(source.close);
      await seedExtraData(source);
      final data = decodeBackupJson(
        encodeBackupJson(await LocalBackupRepository(source).exportData()),
      );

      final target = openDatabase();
      addTearDown(target.close);
      final repo = LocalBackupRepository(target);
      final before = await rowCounts(target);
      final preview = await repo.previewImport(data);
      expect(await rowCounts(target), before);

      final written = await repo.importData(data);
      expect(written.newRoutes, preview.newRoutes);
      expect(written.newPartners, preview.newPartners);
      expect(written.newTours, preview.newTours);
      expect(written.duplicateTours, preview.duplicateTours);
      // Seed route, seed partner and seed tour match; the rest is new.
      expect(preview.newRoutes, 1);
      expect(preview.newPartners, 2);
      expect(preview.newTours, 2);
      expect(preview.duplicateTours, 1);
    });

    test('duplicates inside one file are written once', () async {
      final db = openDatabase();
      addTearDown(db.close);
      final repo = LocalBackupRepository(db);
      const route = BackupRoute(
        id: 1,
        name: 'Weg',
        summit: 'Gipfel',
        area: 'Gebiet',
        grade: 'III',
        description: '',
        isSample: false,
      );
      final data = BackupData(
        exportedOn: DateTime(2025, 6, 1),
        routes: const [route],
        partners: const [
          BackupPartner(id: 1, name: 'Anna'),
          BackupPartner(id: 2, name: '  anna '),
        ],
        tours: [
          BackupTour(
            id: 1,
            routeId: 1,
            date: DateTime(2025, 6, 1),
            style: TourStyle.vorstieg,
            notes: '',
            partnerIds: const [1],
          ),
          BackupTour(
            id: 2,
            routeId: 1,
            date: DateTime(2025, 6, 1),
            style: TourStyle.vorstieg,
            notes: '',
            partnerIds: const [2],
          ),
        ],
        watchlist: const [1],
      );

      final result = await repo.importData(data);
      expect(result.newRoutes, 1);
      expect(result.newPartners, 1);
      expect(result.newTours, 1);
      expect(result.duplicateTours, 1);
      expect(await rowCounts(db), {
        'routes': 15,
        'tours': 2,
        'partners': 2,
        'tour_partners': 2,
        'watchlist': 1,
      });
    });
  });

  group('JSON format', () {
    test(
      'header has format, version and date only, no time or photos',
      () async {
        final db = openDatabase();
        addTearDown(db.close);
        final json = encodeBackupJson(
          await LocalBackupRepository(db).exportData(),
        );
        expect(
          json,
          startsWith(
            '{\n  "format": "gipfelbuch-export",\n  "version": 1,\n  "exportedOn": "',
          ),
        );
        expect(json, isNot(contains('photo')));
        expect(RegExp(r'\d\d:\d\d').hasMatch(json), isFalse);
      },
    );
  });

  group('CSV export', () {
    test('header is exact and empty list yields header only', () {
      expect(
        encodeToursCsv(const []),
        'date,route,summit,area,grade,style,partners,notes\r\n',
      );
    });

    test('quotes comma, quote and newline per RFC 4180', () {
      final entry = TourBookEntry(
        tour: Tour(
          id: 1,
          routeId: 1,
          date: DateTime(2025, 6, 1),
          style: TourStyle.vorstieg,
          notes: 'Komma, "Zitat"\nZeile2',
        ),
        route: const ClimbingRoute(
          id: 1,
          name: 'Weg, lang',
          summit: 'Gipfel',
          area: 'Gebiet',
          grade: 'III',
          description: '',
        ),
        partners: const [
          Partner(id: 1, name: 'Anna'),
          Partner(id: 2, name: 'Ben'),
        ],
      );

      expect(
        encodeToursCsv([entry]),
        'date,route,summit,area,grade,style,partners,notes\r\n'
        '2025-06-01,"Weg, lang",Gipfel,Gebiet,III,Vorstieg,Anna; Ben,'
        '"Komma, ""Zitat""\nZeile2"\r\n',
      );
    });
  });

  group('externalId and deleted (P08 review)', () {
    void expectRejected(String text, BackupError code) {
      expect(
        () => decodeBackupJson(text),
        throwsA(
          isA<BackupFormatException>().having((e) => e.code, 'code', code),
        ),
      );
    }

    Future<void> clearRoutesAndDependents(AppDatabase db) async {
      for (final table in const [
        'tour_partners',
        'tours',
        'partners',
        'watchlist',
        'routes',
      ]) {
        await db.customStatement('DELETE FROM $table');
      }
    }

    Future<void> insertRoute(
      AppDatabase db, {
      required String name,
      String summit = 'Gipfel',
      String area = 'Gebiet',
      String? externalId,
      bool deleted = false,
    }) {
      return db.customStatement(
        '''
        INSERT INTO routes (external_id, name, summit, area, grade,
          description, is_sample, is_deleted)
        VALUES (?, ?, ?, ?, 'III', '', 0, ?)
        ''',
        [externalId, name, summit, area, deleted ? 1 : 0],
      );
    }

    BackupRoute backupRoute({
      required int id,
      required String name,
      String summit = 'Gipfel',
      String area = 'Gebiet',
      String? externalId,
      bool deleted = false,
    }) => BackupRoute(
      id: id,
      name: name,
      summit: summit,
      area: area,
      grade: 'III',
      description: '',
      isSample: false,
      externalId: externalId,
      deleted: deleted,
    );

    BackupData dataWith({
      List<BackupRoute> routes = const [],
      List<BackupTour> tours = const [],
      List<int> watchlist = const [],
    }) => BackupData(
      exportedOn: DateTime(2025, 6, 1),
      routes: routes,
      partners: const [],
      tours: tours,
      watchlist: watchlist,
    );

    BackupTour backupTour({
      required int routeId,
      List<int> partnerIds = const [],
      String notes = '',
    }) => BackupTour(
      id: 1,
      routeId: routeId,
      date: DateTime(2025, 6, 1),
      style: TourStyle.vorstieg,
      notes: notes,
      partnerIds: partnerIds,
    );

    test('export and import keep externalId and deleted state', () async {
      final source = openDatabase();
      addTearDown(source.close);
      await insertRoute(
        source,
        name: 'Importiert',
        externalId: 'TST-0001',
        deleted: true,
      );
      final json = encodeBackupJson(
        await LocalBackupRepository(source).exportData(),
      );
      expect(json, contains('"externalId": "TST-0001"'));
      expect(json, contains('"deleted": true'));
      expect(json, isNot(contains('"externalId": null')));
      final data = decodeBackupJson(json);
      expect(
        data.routes.singleWhere((r) => r.externalId == 'TST-0001').deleted,
        isTrue,
      );

      final target = openDatabase();
      addTearDown(target.close);
      await clearRoutesAndDependents(target);
      await LocalBackupRepository(target).importData(data);

      final row = await target
          .customSelect(
            "SELECT is_deleted FROM routes WHERE external_id = 'TST-0001'",
          )
          .getSingle();
      expect(row.read<int>('is_deleted'), 1);
    });

    test('v1 file without the new fields decodes as null and not deleted', () {
      final data = decodeBackupJson(rawJson(validDocument()));
      expect(data.routes.single.externalId, null);
      expect(data.routes.single.deleted, isFalse);
    });

    test('externalId of wrong type -> invalidField', () async {
      final doc = validDocument();
      (doc['routes'] as List).first['externalId'] = 5;
      expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('blank externalId -> invalidField', () async {
      final doc = validDocument();
      (doc['routes'] as List).first['externalId'] = '  ';
      expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('externalId twice in one file -> invalidField', () async {
      final doc = validDocument();
      final first = (doc['routes'] as List).first as Map<String, Object?>;
      first['externalId'] = 'TST-0001';
      doc['routes'] = <Object?>[
        first,
        <String, Object?>{...first, 'id': 2},
      ];
      expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test('deleted that is not a boolean -> invalidField', () async {
      final doc = validDocument();
      (doc['routes'] as List).first['deleted'] = 'ja';
      expectRejected(rawJson(doc), BackupError.invalidField);
    });

    test(
      'externalId match wins; existing route keeps name and state',
      () async {
        final db = openDatabase();
        addTearDown(db.close);
        await insertRoute(db, name: 'Alt', externalId: 'TST-0001');
        final before = await rowCounts(db);

        final result = await LocalBackupRepository(db).importData(
          dataWith(
            routes: [
              backupRoute(
                id: 1,
                name: 'Neu',
                externalId: 'TST-0001',
                deleted: true,
              ),
            ],
          ),
        );

        expect(result.newRoutes, 0);
        expect(await rowCounts(db), before);
        final row = await db
            .customSelect(
              "SELECT name, is_deleted FROM routes WHERE external_id = 'TST-0001'",
            )
            .getSingle();
        expect(row.read<String>('name'), 'Alt');
        expect(row.read<int>('is_deleted'), 0);
      },
    );

    test('import never restores a deleted route', () async {
      final db = openDatabase();
      addTearDown(db.close);
      await insertRoute(db, name: 'Gelöschter Testweg', deleted: true);

      final result = await LocalBackupRepository(db).importData(
        dataWith(routes: [backupRoute(id: 1, name: 'Gelöschter Testweg')]),
      );

      expect(result.newRoutes, 0);
      final row = await db
          .customSelect(
            "SELECT is_deleted FROM routes WHERE name = 'Gelöschter Testweg'",
          )
          .getSingle();
      expect(row.read<int>('is_deleted'), 1);
    });

    test('name match prefers the visible twin over a deleted one', () async {
      final db = openDatabase();
      addTearDown(db.close);
      await insertRoute(db, name: 'Zwilling', deleted: true);
      await insertRoute(db, name: 'Zwilling');
      final visibleId =
          (await db
                  .customSelect(
                    "SELECT id FROM routes WHERE name = 'Zwilling' AND is_deleted = 0",
                  )
                  .getSingle())
              .read<int>('id');

      await LocalBackupRepository(db).importData(
        dataWith(
          routes: [backupRoute(id: 1, name: 'Zwilling')],
          tours: [backupTour(routeId: 1, notes: 'Zwillingstour')],
        ),
      );

      final tour = await db
          .customSelect(
            "SELECT route_id FROM tours WHERE notes = 'Zwillingstour'",
          )
          .getSingle();
      expect(tour.read<int>('route_id'), visibleId);
    });

    test('broken references in data built in code -> brokenReference, '
        'nothing written', () async {
      final db = openDatabase();
      addTearDown(db.close);
      final repo = LocalBackupRepository(db);
      final before = await rowCounts(db);
      final cases = [
        dataWith(
          routes: [backupRoute(id: 1, name: 'Gueltig')],
          tours: [backupTour(routeId: 99)],
        ),
        dataWith(
          routes: [backupRoute(id: 1, name: 'Gueltig')],
          tours: [
            backupTour(routeId: 1, partnerIds: const [99]),
          ],
        ),
        dataWith(
          routes: [backupRoute(id: 1, name: 'Gueltig')],
          watchlist: const [99],
        ),
      ];

      for (final data in cases) {
        await expectLater(
          repo.previewImport(data),
          throwsA(
            isA<BackupFormatException>().having(
              (e) => e.code,
              'code',
              BackupError.brokenReference,
            ),
          ),
        );
        await expectLater(
          repo.importData(data),
          throwsA(
            isA<BackupFormatException>().having(
              (e) => e.code,
              'code',
              BackupError.brokenReference,
            ),
          ),
        );
      }
      expect(await rowCounts(db), before);
    });
  });
}
