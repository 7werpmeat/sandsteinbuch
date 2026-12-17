import 'package:drift/drift.dart';

import '../../features/backup/domain/backup_data.dart';
import '../../features/routes/domain/route_import_formats.dart';
import '../../features/routes/domain/route_importer.dart';
import '../db/app_database.dart';

/// Writes [batch] atomically (P08). With any issue nothing is written and
/// [RouteImportException] is thrown. Otherwise the source is upserted by name,
/// each route is upserted by externalId, and deleted=true sets is_deleted=1.
/// An unknown route with deleted=true is skipped, not created as deleted.
/// Routes missing from the file are left untouched. Tours and the watchlist
/// are never changed.
Future<RouteImportResult> applyRouteImport(
  AppDatabase db,
  RouteImportBatch batch, {
  DateTime? now,
}) async {
  if (batch.issues.isNotEmpty) throw RouteImportException(batch.issues);
  final source = batch.source;
  final importedOn = formatBackupDate(now ?? DateTime.now());
  var inserted = 0;
  var updated = 0;
  var deleted = 0;
  var unchanged = 0;
  var skipped = 0;

  await db.transaction(() async {
    await db.customStatement(
      '''
      INSERT INTO route_sources (name, data_version, license, imported_on)
      VALUES (?, ?, ?, ?)
      ON CONFLICT(name) DO UPDATE SET
        data_version = excluded.data_version,
        license = excluded.license,
        imported_on = excluded.imported_on
      ''',
      [source.name, source.dataVersion, source.license, importedOn],
    );
    final sourceId =
        (await db
                .customSelect(
                  'SELECT id FROM route_sources WHERE name = ?',
                  variables: [Variable.withString(source.name)],
                )
                .getSingle())
            .read<int>('id');

    for (final route in batch.routes) {
      final rows = await db
          .customSelect(
            '''
            SELECT name, summit, area, grade, description,
              source_id, is_deleted
            FROM routes WHERE external_id = ?
            ''',
            variables: [Variable.withString(route.externalId)],
          )
          .get();
      final isDeleted = route.deleted ? 1 : 0;
      if (rows.isEmpty) {
        if (route.deleted) {
          skipped++;
          continue;
        }
        await db.customStatement(
          '''
          INSERT INTO routes (external_id, source_id, name, summit, area,
            grade, description, is_deleted)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            route.externalId,
            sourceId,
            route.name,
            route.summit,
            route.area,
            route.grade,
            route.description,
            isDeleted,
          ],
        );
        inserted++;
        continue;
      }

      final row = rows.single;
      final wasDeleted = row.read<int>('is_deleted') == 1;
      final contentChanged =
          row.read<String>('name') != route.name ||
          row.read<String>('summit') != route.summit ||
          row.read<String>('area') != route.area ||
          row.read<String>('grade') != route.grade ||
          row.read<String>('description') != route.description ||
          row.read<int?>('source_id') != sourceId;
      if (!contentChanged && wasDeleted == route.deleted) {
        unchanged++;
        continue;
      }
      await db.customStatement(
        '''
        UPDATE routes SET name = ?, summit = ?, area = ?, grade = ?,
          description = ?, source_id = ?, is_deleted = ?
        WHERE external_id = ?
        ''',
        [
          route.name,
          route.summit,
          route.area,
          route.grade,
          route.description,
          sourceId,
          isDeleted,
          route.externalId,
        ],
      );
      if (route.deleted && !wasDeleted) {
        deleted++;
      } else {
        updated++;
      }
    }
  });

  db.notifyUpdates({
    const TableUpdate('routes'),
    const TableUpdate('route_sources'),
  });
  return RouteImportResult(
    inserted: inserted,
    updated: updated,
    deleted: deleted,
    unchanged: unchanged,
    skipped: skipped,
  );
}

/// Sources of all imported route data, ordered by name (for the source hint).
Future<List<RouteSourceInfo>> loadRouteSources(AppDatabase db) async {
  final rows = await db
      .customSelect(
        'SELECT name, data_version, license FROM route_sources ORDER BY name',
      )
      .get();
  return [
    for (final row in rows)
      RouteSourceInfo(
        name: row.read<String>('name'),
        dataVersion: row.read<String>('data_version'),
        license: row.read<String>('license'),
      ),
  ];
}

/// Route file bundled from a local, gitignored folder (owner decision
/// 2026-11-16). It holds real data and must never be committed or published.
const bundledRoutesAsset = 'assets/private/sandstein-routes.json';

/// Imports the bundled route file once per data version and then removes the
/// sample routes that have no tours. Returns null when [load] finds no file or
/// this data version is already imported.
Future<RouteImportResult?> importBundledRoutes(
  AppDatabase db,
  Future<String?> Function() load,
) async {
  final text = await load();
  if (text == null) return null;
  final batch = const JsonRouteImporter().parse(text);
  final known = await db
      .customSelect(
        'SELECT 1 FROM route_sources WHERE name = ? AND data_version = ?',
        variables: [
          Variable.withString(batch.source.name),
          Variable.withString(batch.source.dataVersion),
        ],
      )
      .get();
  if (known.isNotEmpty) return null;
  final result = await applyRouteImport(db, batch);
  await removeSampleRoutes(db);
  return result;
}

/// Deletes the invented sample routes, except those with tours.
Future<void> removeSampleRoutes(AppDatabase db) async {
  const unused =
      'SELECT id FROM routes WHERE is_sample = 1 '
      'AND id NOT IN (SELECT route_id FROM tours)';
  await db.transaction(() async {
    await db.customStatement(
      'DELETE FROM watchlist WHERE route_id IN ($unused)',
    );
    await db.customStatement('DELETE FROM routes WHERE id IN ($unused)');
  });
  db.notifyUpdates({
    const TableUpdate('routes'),
    const TableUpdate('watchlist'),
  });
}
