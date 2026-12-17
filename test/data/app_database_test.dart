import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_partner_repository.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/domain/tour_book_entry.dart';

void main() {
  test(
    'creates all tables and synthetic seed data without time fields',
    () async {
      final database = AppDatabase(
        seedSampleData: true,
        executor: NativeDatabase.memory(),
      );
      addTearDown(database.close);

      final routeRows = await database
          .customSelect('SELECT * FROM routes')
          .get();
      final tourRows = await database.customSelect('SELECT * FROM tours').get();
      final partnerRows = await database
          .customSelect('SELECT * FROM partners')
          .get();
      final linkRows = await database
          .customSelect('SELECT * FROM tour_partners')
          .get();
      final tourColumns = await database
          .customSelect('PRAGMA table_info(tours)')
          .get();
      final tourColumnNames = [
        for (final row in tourColumns) row.read<String>('name'),
      ];

      expect(routeRows, hasLength(1 + AppDatabase.sampleRoutes.length));
      expect(routeRows.first.read<String>('name'), 'Beispielweg');
      expect(tourRows, hasLength(1));
      expect(tourRows.single.read<String>('date'), '2025-01-01');
      expect(partnerRows, hasLength(1));
      expect(linkRows, hasLength(1));
      expect(tourColumnNames, containsAll(['route_id', 'date', 'style']));
      expect(tourColumnNames, isNot(contains('time')));
      expect(tourColumnNames, isNot(contains('duration')));
    },
  );

  test('repositories store date-only tours and linked partners', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final routeRepository = LocalRouteRepository(database);
    final tourRepository = LocalTourRepository(database);
    final partnerRepository = LocalPartnerRepository(database);

    final route = (await routeRepository.getAllRoutes()).first;
    final tourId = await tourRepository.create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 6, 5, 18, 21),
        style: TourStyle.rotpunkt,
        notes: 'Testeintrag',
      ),
    );
    final partnerId = await partnerRepository.createPartner('Testpartner');
    await tourRepository.update(
      Tour(
        id: tourId,
        routeId: route.id,
        date: DateTime(2026, 6, 5),
        style: TourStyle.rotpunkt,
        notes: 'Testeintrag',
      ),
      partnerIds: [partnerId],
    );

    final savedTour = await tourRepository.watchById(tourId).first;
    final savedTourDate = await database
        .customSelect(
          'SELECT date FROM tours WHERE id = ?',
          variables: [Variable.withInt(tourId)],
        )
        .getSingle();
    final linkRows = await database
        .customSelect(
          'SELECT * FROM tour_partners WHERE tour_id = ? AND partner_id = ?',
          variables: [Variable.withInt(tourId), Variable.withInt(partnerId)],
        )
        .get();

    expect(savedTour, isA<TourBookEntry>());
    expect(savedTour!.tour.date, DateTime(2026, 6, 5));
    expect(savedTour.tour.style, TourStyle.rotpunkt);
    expect(savedTour.partners.single.name, 'Testpartner');
    expect(savedTourDate.read<String>('date'), '2026-06-05');
    expect(linkRows, hasLength(1));
  });

  test(
    'tour stream emits its initial value and updates after creating a tour',
    () async {
      final database = AppDatabase(
        seedSampleData: true,
        executor: NativeDatabase.memory(),
      );
      addTearDown(database.close);
      final tourRepository = LocalTourRepository(database);
      final routeRepository = LocalRouteRepository(database);
      final route = (await routeRepository.getAllRoutes()).first;
      final iterator = StreamIterator(tourRepository.watchAll());
      addTearDown(iterator.cancel);

      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, hasLength(1));

      await tourRepository.create(
        Tour(
          id: 0,
          routeId: route.id,
          date: DateTime(2026, 8, 12),
          style: TourStyle.alleingang,
          notes: '',
        ),
      );

      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, hasLength(2));
      expect(iterator.current.first.tour.date, DateTime(2026, 8, 12));
    },
  );

  test('created tour and partners survive reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp(
      'gipfelbuch-p02-restart-',
    );
    var database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase(File('${directory.path}/gipfelbuch.sqlite')),
    );
    addTearDown(() async {
      await database.close();
      await directory.delete(recursive: true);
    });

    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final partnerId = await LocalPartnerRepository(database)
        .createPartner('Neuer Partner');
    final tourId = await LocalTourRepository(database).create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 9, 14),
        style: TourStyle.vorstieg,
        notes: 'Persistenter Eintrag',
      ),
      partnerIds: [partnerId],
    );

    await database.close();
    database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase(File('${directory.path}/gipfelbuch.sqlite')),
    );
    final savedEntry = await LocalTourRepository(database)
        .watchById(tourId)
        .first;

    expect(savedEntry != null, isTrue);
    expect(savedEntry!.tour.date, DateTime(2026, 9, 14));
    expect(savedEntry.tour.notes, 'Persistenter Eintrag');
    expect(savedEntry.partners.single.name, 'Neuer Partner');
  });

  test('tour updates replace rather than accumulate partner links', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final partners = LocalPartnerRepository(database);
    final firstPartnerId = await partners.createPartner('Erster Partner');
    final secondPartnerId = await partners.createPartner('Zweiter Partner');
    final tours = LocalTourRepository(database);
    final tour = Tour(
      id: 0,
      routeId: route.id,
      date: DateTime(2026, 7, 1),
      style: TourStyle.nachstieg,
      notes: '',
    );
    final tourId = await tours.create(tour, partnerIds: [firstPartnerId]);

    await tours.update(
      Tour(
        id: tourId,
        routeId: route.id,
        date: tour.date,
        style: tour.style,
        notes: tour.notes,
      ),
      partnerIds: [secondPartnerId, secondPartnerId],
    );
    final savedEntry = await tours.watchById(tourId).first;

    expect(savedEntry!.partners, hasLength(1));
    expect(savedEntry.partners.single.id, secondPartnerId);
  });

  test('deleting a tour cascades to its partner links', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final partnerId = await LocalPartnerRepository(database)
        .createPartner('Verknüpfter Partner');
    final tours = LocalTourRepository(database);
    final tourId = await tours.create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 7, 2),
        style: TourStyle.alleingang,
        notes: '',
      ),
      partnerIds: [partnerId],
    );

    await tours.delete(tourId);
    final links = await database
        .customSelect(
          'SELECT * FROM tour_partners WHERE tour_id = ?',
          variables: [Variable.withInt(tourId)],
        )
        .get();

    expect(links, isEmpty);
  });

  test('deleting a tour emits null from its detail stream', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final tours = LocalTourRepository(database);
    final tourId = await tours.create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 7, 3),
        style: TourStyle.rotpunkt,
        notes: '',
      ),
    );
    final iterator = StreamIterator(tours.watchById(tourId));
    addTearDown(iterator.cancel);

    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current != null, isTrue);
    await tours.delete(tourId);

    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current == null, isTrue);
  });

  test('partner stream emits changes from the partner repository', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final partners = LocalPartnerRepository(database);
    final iterator = StreamIterator(partners.watchAll());
    addTearDown(iterator.cancel);

    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, hasLength(1));
    await partners.createPartner('Zusätzlicher Partner');

    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, hasLength(2));
    expect(iterator.current.last.name, 'Zusätzlicher Partner');
  });

  test('tour stream sorts entries newest first', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final route = (await LocalRouteRepository(database).getAllRoutes()).first;
    final tours = LocalTourRepository(database);
    await tours.create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 4, 3),
        style: TourStyle.nachstieg,
        notes: 'Älter',
      ),
    );
    await tours.create(
      Tour(
        id: 0,
        routeId: route.id,
        date: DateTime(2026, 5, 6),
        style: TourStyle.vorstieg,
        notes: 'Neuer',
      ),
    );

    final entries = await tours.watchAll().first;

    expect(entries.first.tour.notes, 'Neuer');
    expect(entries.last.tour.notes, 'Synthetischer Beispieldatensatz.');
    expect(entries.last.tour.date, DateTime(2025, 1, 1));
  });

  test('all seed routes are marked as samples with own text', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);

    final routes = await LocalRouteRepository(database).getAllRoutes();

    expect(routes, hasLength(14));
    for (final route in routes) {
      expect(route.isSample, isTrue, reason: route.name);
      expect(route.name, startsWith('Beispiel'));
      expect(route.area, startsWith('Beispielgebiet'));
      expect(
        route.description,
        anyOf(
          'Synthetischer Beispieldatensatz.',
          AppDatabase.sampleDescription,
        ),
      );
    }
  });

  test('migrates a v1 database to v2 without losing tours', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE routes (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL, summit TEXT NOT NULL, area TEXT NOT NULL,
              grade TEXT NOT NULL, pitches INTEGER NOT NULL CHECK (pitches > 0),
              description TEXT NOT NULL)''');
          raw.execute('''
            CREATE TABLE tours (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              route_id INTEGER NOT NULL REFERENCES routes(id),
              date TEXT NOT NULL, style TEXT NOT NULL,
              notes TEXT NOT NULL DEFAULT '', photo_path TEXT)''');
          raw.execute('''
            CREATE TABLE partners (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL)''');
          raw.execute('''
            CREATE TABLE tour_partners (
              tour_id INTEGER NOT NULL REFERENCES tours(id) ON DELETE CASCADE,
              partner_id INTEGER NOT NULL
                REFERENCES partners(id) ON DELETE CASCADE,
              PRIMARY KEY (tour_id, partner_id))''');
          raw.execute(
            "INSERT INTO routes (name, summit, area, grade, pitches, "
            "description) VALUES ('Beispielweg', 'Beispielgipfel', "
            "'Beispielgebiet', 'III', 1, 'Synthetischer Beispieldatensatz.')",
          );
          raw.execute(
            "INSERT INTO routes (name, summit, area, grade, pitches, "
            "description) VALUES ('Eigener Weg', 'Eigener Gipfel', "
            "'Eigenes Gebiet', 'VIIa', 2, 'Selbst angelegt.')",
          );
          raw.execute(
            "INSERT INTO tours (route_id, date, style) "
            "VALUES (2, '2026-05-01', 'Vorstieg')",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(database.close);

    final routes = await LocalRouteRepository(database).getAllRoutes();
    final tours = await database.customSelect('SELECT * FROM tours').get();

    expect(routes, hasLength(2 + AppDatabase.sampleRoutes.length));
    expect(routes[0].isSample, isTrue);
    expect(routes[1].name, 'Eigener Weg');
    expect(routes[1].isSample, isFalse);
    expect(routes.skip(2).every((route) => route.isSample), isTrue);
    expect(tours.single.read<int>('route_id'), 2);
    expect(
      await database.customSelect('SELECT * FROM watchlist').get(),
      isEmpty,
    );
  });

  test('migrates a v4 database to v5 keeping routes and tours', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE routes (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL, summit TEXT NOT NULL, area TEXT NOT NULL,
              grade TEXT NOT NULL, pitches INTEGER NOT NULL CHECK (pitches > 0),
              description TEXT NOT NULL,
              is_sample INTEGER NOT NULL DEFAULT 0)''');
          raw.execute('''
            CREATE TABLE tours (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              route_id INTEGER NOT NULL REFERENCES routes(id),
              date TEXT NOT NULL,
              style TEXT NOT NULL CHECK (
                style IN ('Vorstieg', 'Nachstieg', 'Rotpunkt', 'Alleingang')),
              notes TEXT NOT NULL DEFAULT '', photo_path TEXT)''');
          raw.execute('''
            CREATE TABLE partners (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL)''');
          raw.execute('''
            CREATE TABLE tour_partners (
              tour_id INTEGER NOT NULL REFERENCES tours(id) ON DELETE CASCADE,
              partner_id INTEGER NOT NULL
                REFERENCES partners(id) ON DELETE CASCADE,
              PRIMARY KEY (tour_id, partner_id))''');
          raw.execute('''
            CREATE TABLE watchlist (
              route_id INTEGER NOT NULL PRIMARY KEY
                REFERENCES routes(id) ON DELETE CASCADE)''');
          raw.execute('''
            CREATE TABLE settings (
              key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)''');
          raw.execute(
            "INSERT INTO routes (name, summit, area, grade, pitches, "
            "description) VALUES ('Eigener Weg', 'Eigener Gipfel', "
            "'Eigenes Gebiet', 'VIIa', 2, 'Selbst angelegt.')",
          );
          raw.execute(
            "INSERT INTO tours (route_id, date, style) "
            "VALUES (1, '2026-05-01', 'Vorstieg')",
          );
          raw.execute('PRAGMA user_version = 4');
        },
      ),
    );
    addTearDown(database.close);

    final columns = [
      for (final row
          in await database.customSelect('PRAGMA table_info(routes)').get())
        row.read<String>('name'),
    ];
    final route = (await LocalRouteRepository(database).getAllRoutes()).single;
    final tours = await database.customSelect('SELECT * FROM tours').get();
    final sources = await database
        .customSelect('SELECT * FROM route_sources')
        .get();
    final uniqueIndexes = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name = 'routes_external_id'",
        )
        .get();

    expect(columns, containsAll(['external_id', 'source_id', 'is_deleted']));
    expect(route.name, 'Eigener Weg');
    expect(tours.single.read<int>('route_id'), 1);
    expect(sources, isEmpty);
    expect(uniqueIndexes, hasLength(1));
    await expectLater(
      database.customStatement(
        "INSERT INTO routes (external_id, name, summit, area, grade, "
        "description) VALUES ('X-1', 'A', 'A', 'A', 'I', ''), "
        "('X-1', 'B', 'B', 'B', 'I', '')",
      ),
      throwsA(anything),
    );
  });

  test('migrates a v5 database to v6 dropping pitches, keeping data', () async {
    final database = AppDatabase(
      executor: NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE route_sources (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL UNIQUE, data_version TEXT NOT NULL,
              license TEXT NOT NULL, imported_on TEXT NOT NULL)''');
          raw.execute('''
            CREATE TABLE routes (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL, summit TEXT NOT NULL, area TEXT NOT NULL,
              grade TEXT NOT NULL,
              pitches INTEGER NOT NULL CHECK (pitches > 0),
              description TEXT NOT NULL,
              is_sample INTEGER NOT NULL DEFAULT 0,
              external_id TEXT,
              source_id INTEGER REFERENCES route_sources(id),
              is_deleted INTEGER NOT NULL DEFAULT 0)''');
          raw.execute(
            'CREATE UNIQUE INDEX routes_external_id ON routes(external_id)',
          );
          raw.execute('''
            CREATE TABLE tours (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              route_id INTEGER NOT NULL REFERENCES routes(id),
              date TEXT NOT NULL, style TEXT NOT NULL,
              notes TEXT NOT NULL DEFAULT '', photo_path TEXT)''');
          raw.execute('''
            CREATE TABLE watchlist (
              route_id INTEGER NOT NULL PRIMARY KEY
                REFERENCES routes(id) ON DELETE CASCADE)''');
          raw.execute(
            "INSERT INTO routes (name, summit, area, grade, pitches, "
            "description, external_id) VALUES ('Eigener Weg', 'Gipfel', "
            "'Gebiet', 'VIIa', 3, 'Selbst angelegt.', 'X-1')",
          );
          raw.execute(
            "INSERT INTO tours (route_id, date, style) "
            "VALUES (1, '2026-05-01', 'Vorstieg')",
          );
          raw.execute('INSERT INTO watchlist (route_id) VALUES (1)');
          raw.execute('PRAGMA user_version = 5');
        },
      ),
    );
    addTearDown(database.close);

    final columns = [
      for (final row
          in await database.customSelect('PRAGMA table_info(routes)').get())
        row.read<String>('name'),
    ];
    final route = (await LocalRouteRepository(database).getAllRoutes()).single;

    expect(columns, isNot(contains('pitches')));
    expect(route.name, 'Eigener Weg');
    expect(
      (await database.customSelect('SELECT route_id FROM tours').getSingle())
          .read<int>('route_id'),
      1,
    );
    expect(
      await database.customSelect('SELECT route_id FROM watchlist').get(),
      hasLength(1),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO routes (external_id, name, summit, area, grade, "
        "description) VALUES ('X-1', 'B', 'B', 'B', 'I', '')",
      ),
      throwsA(anything),
    );
  });

  test('watchlist stream follows setWatched', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final repository = LocalRouteRepository(database);
    final emitted = <Set<int>>[];
    final sub = repository.watchWatchlist().listen(emitted.add);
    addTearDown(sub.cancel);

    await pumpEventQueue();
    await repository.setWatched(3, watched: true);
    await repository.setWatched(3, watched: true); // idempotent
    await repository.setWatched(5, watched: true);
    await pumpEventQueue();
    expect(emitted.last, {3, 5});

    await repository.setWatched(3, watched: false);
    await pumpEventQueue();
    expect(emitted.last, {5});
  });
}
