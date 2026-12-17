import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

class AppDatabase extends GeneratedDatabase {
  /// [seedSampleData] fills a new database with invented sample data. Only
  /// tests use it: new installs start empty (owner decision 2026-12-07).
  AppDatabase({QueryExecutor? executor, this.seedSampleData = false})
    : super(executor ?? driftDatabase(name: 'gipfelbuch'));

  final bool seedSampleData;

  @override
  int get schemaVersion => 6;

  /// Local key/value settings (P05, schema v4): theme, language, name, goal.
  static const String _createSettings = '''
    CREATE TABLE settings (
      key TEXT NOT NULL PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''';

  /// Routes the climber wants to do (mockup D5, schema v3).
  static const String _createWatchlist = '''
    CREATE TABLE watchlist (
      route_id INTEGER NOT NULL PRIMARY KEY
        REFERENCES routes(id) ON DELETE CASCADE
    )
  ''';

  /// Import sources of route data (P08, schema v5). One row per source name.
  static const String _createRouteSources = '''
    CREATE TABLE route_sources (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      data_version TEXT NOT NULL,
      license TEXT NOT NULL,
      imported_on TEXT NOT NULL
    )
  ''';

  /// Stable id of imported routes (P08); NULL for local and sample routes.
  static const String _routesExternalIdIndex =
      'CREATE UNIQUE INDEX routes_external_id ON routes(external_id)';

  /// Invented example routes (P03). Names, areas and texts are made up; no
  /// real route data (Masterplan I2). Grades spread over the Saxon scale.
  static const List<(String, String, String, String)> sampleRoutes = [
    ('Beispielkante', 'Beispielturm', 'Beispielgebiet Nord', 'I'),
    ('Beispielkamin', 'Beispielturm', 'Beispielgebiet Nord', 'II'),
    ('Beispielriss', 'Beispielnadel', 'Beispielgebiet Nord', 'IV'),
    ('Beispielplatte', 'Beispielnadel', 'Beispielgebiet Nord', 'V'),
    ('Beispielverschneidung', 'Beispielwand', 'Beispielgebiet Süd', 'VI'),
    ('Beispieldach', 'Beispielwand', 'Beispielgebiet Süd', 'VIIa'),
    ('Beispielquergang', 'Beispielwand', 'Beispielgebiet Süd', 'VIIb'),
    ('Beispielpfeiler', 'Beispielkopf', 'Beispielgebiet Süd', 'VIIc'),
    ('Beispielwulst', 'Beispielkopf', 'Beispielgebiet West', 'VIIIa'),
    ('Beispielschuppe', 'Beispielstein', 'Beispielgebiet West', 'VIIIc'),
    ('Beispielüberhang', 'Beispielstein', 'Beispielgebiet West', 'IXb'),
    ('Beispielgrat', 'Beispielspitze', 'Beispielgebiet West', 'Xa'),
    ('Beispielwand', 'Beispielspitze', 'Beispielgebiet West', 'XIc'),
  ];

  static const String sampleDescription =
      'Erfundener Beispielweg, keine echten Wegedaten.';

  /// [withLegacyPitches] is for the v1 -> v2 upgrade, where the table still
  /// has the `pitches` column (dropped in v6).
  Future<void> _insertSampleRoutes({bool withLegacyPitches = false}) async {
    for (final (name, summit, area, grade) in sampleRoutes) {
      await customInsert(
        withLegacyPitches
            ? '''
        INSERT INTO routes
          (name, summit, area, grade, pitches, description, is_sample)
        VALUES (?, ?, ?, ?, 1, ?, 1)
        '''
            : '''
        INSERT INTO routes
          (name, summit, area, grade, description, is_sample)
        VALUES (?, ?, ?, ?, ?, 1)
        ''',
        variables: [
          Variable.withString(name),
          Variable.withString(summit),
          Variable.withString(area),
          Variable.withString(grade),
          Variable.withString(sampleDescription),
        ],
      );
    }
  }

  @override
  Iterable<TableInfo> get allTables => const <TableInfo>[];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(_createRouteSources);
      await customStatement('''
        CREATE TABLE routes (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          summit TEXT NOT NULL,
          area TEXT NOT NULL,
          grade TEXT NOT NULL,
          description TEXT NOT NULL,
          is_sample INTEGER NOT NULL DEFAULT 0,
          external_id TEXT,
          source_id INTEGER REFERENCES route_sources(id),
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await customStatement(_routesExternalIdIndex);
      await customStatement('''
        CREATE TABLE tours (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          route_id INTEGER NOT NULL REFERENCES routes(id),
          date TEXT NOT NULL,
          style TEXT NOT NULL CHECK (
            style IN ('Vorstieg', 'Nachstieg', 'Rotpunkt', 'Alleingang')
          ),
          notes TEXT NOT NULL DEFAULT '',
          photo_path TEXT
        )
      ''');
      await customStatement('''
        CREATE TABLE partners (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE tour_partners (
          tour_id INTEGER NOT NULL REFERENCES tours(id) ON DELETE CASCADE,
          partner_id INTEGER NOT NULL REFERENCES partners(id) ON DELETE CASCADE,
          PRIMARY KEY (tour_id, partner_id)
        )
      ''');

      await customStatement(_createWatchlist);
      await customStatement(_createSettings);
      if (!seedSampleData) return;
      await customInsert(
        '''
        INSERT INTO routes
          (name, summit, area, grade, description, is_sample)
        VALUES (?, ?, ?, ?, ?, 1)
        ''',
        variables: [
          Variable.withString('Beispielweg'),
          Variable.withString('Beispielgipfel'),
          Variable.withString('Beispielgebiet'),
          Variable.withString('III'),
          Variable.withString('Synthetischer Beispieldatensatz.'),
        ],
      );
      await customInsert(
        'INSERT INTO partners (name) VALUES (?)',
        variables: [Variable.withString('Beispielpartner')],
      );
      await customInsert('''
        INSERT INTO tours (route_id, date, style, notes)
        VALUES (1, '2025-01-01', 'Vorstieg', 'Synthetischer Beispieldatensatz.')
        ''');
      await customInsert(
        'INSERT INTO tour_partners (tour_id, partner_id) VALUES (1, 1)',
      );
      await _insertSampleRoutes();
    },
    onUpgrade: (_, from, to) async {
      if (from < 2) {
        await customStatement(
          'ALTER TABLE routes ADD COLUMN is_sample INTEGER NOT NULL DEFAULT 0',
        );
        // The only v1 route is the synthetic seed.
        await customStatement(
          "UPDATE routes SET is_sample = 1 WHERE name = 'Beispielweg' "
          "AND description = 'Synthetischer Beispieldatensatz.'",
        );
        await _insertSampleRoutes(withLegacyPitches: true);
      }
      if (from < 3) await customStatement(_createWatchlist);
      if (from < 4) await customStatement(_createSettings);
      if (from < 5) {
        // Soft delete keeps tours on withdrawn routes visible (P08).
        await customStatement(_createRouteSources);
        await customStatement('ALTER TABLE routes ADD COLUMN external_id TEXT');
        await customStatement(
          'ALTER TABLE routes ADD COLUMN source_id INTEGER REFERENCES route_sources(id)',
        );
        await customStatement(
          'ALTER TABLE routes ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0',
        );
        await customStatement(_routesExternalIdIndex);
      }
      if (from < 6) {
        // Pitches removed: the data source has no pitch counts. Rebuild the
        // table, because SQLite cannot drop a column used in a CHECK.
        await customStatement('''
        CREATE TABLE routes_new (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          summit TEXT NOT NULL,
          area TEXT NOT NULL,
          grade TEXT NOT NULL,
          description TEXT NOT NULL,
          is_sample INTEGER NOT NULL DEFAULT 0,
          external_id TEXT,
          source_id INTEGER REFERENCES route_sources(id),
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
        ''');
        await customStatement('''
        INSERT INTO routes_new (id, name, summit, area, grade, description,
          is_sample, external_id, source_id, is_deleted)
        SELECT id, name, summit, area, grade, description,
          is_sample, external_id, source_id, is_deleted FROM routes
        ''');
        await customStatement('DROP TABLE routes');
        await customStatement('ALTER TABLE routes_new RENAME TO routes');
        await customStatement(_routesExternalIdIndex);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Stream<T> watchQuery<T>(
    Future<T> Function() query, {
    required Set<String> tables,
  }) {
    final updateQuery = TableUpdateQuery.allOf([
      for (final table in tables) TableUpdateQuery.onTableName(table),
    ]);

    return Stream.multi((controller) {
      var isCancelled = false;
      var isQueryRunning = false;
      var refreshPending = false;
      late final StreamSubscription<Set<TableUpdate>> updates;

      Future<void> refresh() async {
        if (isQueryRunning) {
          refreshPending = true;
          return;
        }

        isQueryRunning = true;
        do {
          refreshPending = false;
          try {
            final result = await query();
            if (!isCancelled) controller.add(result);
          } on Object catch (error, stackTrace) {
            if (!isCancelled) controller.addError(error, stackTrace);
          }
        } while (refreshPending && !isCancelled);
        isQueryRunning = false;
      }

      updates = tableUpdates(updateQuery).listen(
        (_) => unawaited(refresh()),
        onError: (Object error, StackTrace stackTrace) {
          if (!isCancelled) controller.addError(error, stackTrace);
        },
      );
      controller.onCancel = () async {
        isCancelled = true;
        await updates.cancel();
      };
      unawaited(refresh());
    });
  }
}
