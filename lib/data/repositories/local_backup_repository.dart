import 'package:drift/drift.dart';

import '../../features/backup/domain/backup_data.dart';
import '../../features/backup/domain/backup_repository.dart';
import '../../features/log/domain/tour.dart';
import '../db/app_database.dart';

class LocalBackupRepository implements BackupRepository {
  const LocalBackupRepository(this._database);

  final AppDatabase _database;

  @override
  Future<BackupData> exportData() async {
    final routeRows = await _database
        .customSelect(
          'SELECT id, name, summit, area, grade, description, '
          'is_sample, external_id, is_deleted FROM routes ORDER BY id',
        )
        .get();
    final partnerRows = await _database
        .customSelect('SELECT id, name FROM partners ORDER BY id')
        .get();
    final tourRows = await _database
        .customSelect(
          'SELECT id, route_id, date, style, notes FROM tours ORDER BY id',
        )
        .get();
    final tourPartnerRows = await _database
        .customSelect(
          'SELECT tour_id, partner_id FROM tour_partners ORDER BY partner_id',
        )
        .get();
    final watchRows = await _database
        .customSelect('SELECT route_id FROM watchlist ORDER BY route_id')
        .get();

    final partnersByTour = <int, List<int>>{};
    for (final row in tourPartnerRows) {
      partnersByTour
          .putIfAbsent(row.read<int>('tour_id'), () => [])
          .add(row.read<int>('partner_id'));
    }

    return BackupData(
      exportedOn: DateTime.now(),
      routes: [
        for (final row in routeRows)
          BackupRoute(
            id: row.read<int>('id'),
            name: row.read<String>('name'),
            summit: row.read<String>('summit'),
            area: row.read<String>('area'),
            grade: row.read<String>('grade'),
            description: row.read<String>('description'),
            isSample: row.read<int>('is_sample') == 1,
            externalId: row.read<String?>('external_id'),
            deleted: row.read<int>('is_deleted') == 1,
          ),
      ],
      partners: [
        for (final row in partnerRows)
          BackupPartner(
            id: row.read<int>('id'),
            name: row.read<String>('name'),
          ),
      ],
      tours: [
        for (final row in tourRows)
          BackupTour(
            id: row.read<int>('id'),
            routeId: row.read<int>('route_id'),
            date: DateTime.parse(row.read<String>('date')),
            style: TourStyle.fromDatabase(row.read<String>('style')),
            notes: row.read<String>('notes'),
            partnerIds: partnersByTour[row.read<int>('id')] ?? const [],
          ),
      ],
      watchlist: [for (final row in watchRows) row.read<int>('route_id')],
    );
  }

  @override
  Future<ImportPreview> previewImport(BackupData data) async {
    final plan = await _plan(data);
    return plan.preview;
  }

  @override
  Future<ImportPreview> importData(BackupData data) async {
    // Any exception inside the callback rolls back every write below.
    final preview = await _database.transaction<ImportPreview>(() async {
      final plan = await _plan(data);
      final routeIds = Map<String, int>.of(plan.existingRouteIds);
      final partnerIds = Map<String, int>.of(plan.existingPartnerIds);

      for (final entry in plan.newRoutes.entries) {
        final route = entry.value;
        routeIds[entry.key] = await _database.customInsert(
          '''
          INSERT INTO routes
            (external_id, name, summit, area, grade, description,
             is_sample, is_deleted)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          variables: [
            Variable<String>(route.externalId),
            Variable.withString(route.name),
            Variable.withString(route.summit),
            Variable.withString(route.area),
            Variable.withString(route.grade),
            Variable.withString(route.description),
            Variable.withInt(route.isSample ? 1 : 0),
            Variable.withInt(route.deleted ? 1 : 0),
          ],
        );
      }

      for (final partner in plan.newPartners) {
        partnerIds[_partnerKey(partner.name)] = await _database.customInsert(
          'INSERT INTO partners (name) VALUES (?)',
          variables: [Variable.withString(partner.name)],
        );
      }

      for (final tour in plan.newTours) {
        final tourId = await _database.customInsert(
          '''
          INSERT INTO tours (route_id, date, style, notes)
          VALUES (?, ?, ?, ?)
          ''',
          variables: [
            Variable.withInt(routeIds[plan.routeTargetById[tour.routeId]!]!),
            Variable.withString(formatBackupDate(tour.date)),
            Variable.withString(tour.style.databaseValue),
            Variable.withString(tour.notes),
          ],
        );
        final linkedPartnerIds = <int>{
          for (final partnerId in tour.partnerIds)
            partnerIds[plan.partnerKeyById[partnerId]!]!,
        };
        for (final linkedId in linkedPartnerIds) {
          await _database.customStatement(
            'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, ?)',
            [tourId, linkedId],
          );
        }
      }

      for (final routeId in data.watchlist) {
        await _database.customStatement(
          'INSERT OR IGNORE INTO watchlist (route_id) VALUES (?)',
          [routeIds[plan.routeTargetById[routeId]!]!],
        );
      }

      return plan.preview;
    });

    _database.notifyUpdates({
      const TableUpdate('routes'),
      const TableUpdate('tours'),
      const TableUpdate('partners'),
      const TableUpdate('tour_partners'),
      const TableUpdate('watchlist'),
    });
    return preview;
  }

  /// Reads the database and decides what an import writes. Writes nothing.
  Future<_ImportPlan> _plan(BackupData data) async {
    // Visible routes first, so a name match prefers them over deleted twins.
    final routeRows = await _database
        .customSelect(
          'SELECT id, name, summit, area, external_id FROM routes '
          'ORDER BY is_deleted, id',
        )
        .get();
    final partnerRows = await _database
        .customSelect('SELECT id, name FROM partners ORDER BY id')
        .get();
    final tourRows = await _database
        .customSelect('SELECT id, route_id, date, style, notes FROM tours')
        .get();
    final tourPartnerRows = await _database
        .customSelect('SELECT tour_id, partner_id FROM tour_partners')
        .get();

    final existingRouteIds = <String, int>{};
    final dbRouteKeyById = <int, String>{};
    for (final row in routeRows) {
      final id = row.read<int>('id');
      final key = _routeKey(
        row.read<String>('name'),
        row.read<String>('summit'),
        row.read<String>('area'),
      );
      dbRouteKeyById[id] = key;
      final externalId = row.read<String?>('external_id');
      if (externalId != null) {
        existingRouteIds[_externalTarget(externalId)] = id;
      }
      existingRouteIds.putIfAbsent(_nameTarget(key), () => id);
    }

    final existingPartnerIds = <String, int>{};
    final dbPartnerKeyById = <int, String>{};
    for (final row in partnerRows) {
      final key = _partnerKey(row.read<String>('name'));
      dbPartnerKeyById[row.read<int>('id')] = key;
      existingPartnerIds.putIfAbsent(key, () => row.read<int>('id'));
    }

    final dbPartnerKeysByTour = <int, List<String>>{};
    for (final row in tourPartnerRows) {
      dbPartnerKeysByTour
          .putIfAbsent(row.read<int>('tour_id'), () => [])
          .add(dbPartnerKeyById[row.read<int>('partner_id')]!);
    }

    // Tour keys already in the database, so re-imports are recognised.
    final seenTourKeys = <String>{
      for (final row in tourRows)
        _tourKey(
          dbRouteKeyById[row.read<int>('route_id')]!,
          row.read<String>('date'),
          row.read<String>('style'),
          row.read<String>('notes'),
          dbPartnerKeysByTour[row.read<int>('id')] ?? const [],
        ),
    };

    final routeKeyById = {
      for (final route in data.routes)
        route.id: _routeKey(route.name, route.summit, route.area),
    };
    final routeTargetById = {
      for (final route in data.routes) route.id: _routeTarget(route),
    };
    final partnerKeyById = {
      for (final partner in data.partners)
        partner.id: _partnerKey(partner.name),
    };

    // Data built in code skips decodeBackupJson, so references are checked here.
    for (final tour in data.tours) {
      if (!routeKeyById.containsKey(tour.routeId)) {
        throw const BackupFormatException(
          BackupError.brokenReference,
          'routeId',
        );
      }
      for (final partnerId in tour.partnerIds) {
        if (!partnerKeyById.containsKey(partnerId)) {
          throw const BackupFormatException(
            BackupError.brokenReference,
            'partnerIds',
          );
        }
      }
    }
    for (final routeId in data.watchlist) {
      if (!routeKeyById.containsKey(routeId)) {
        throw const BackupFormatException(
          BackupError.brokenReference,
          'watchlist',
        );
      }
    }

    final newRoutes = <String, BackupRoute>{};
    for (final route in data.routes) {
      final key = routeTargetById[route.id]!;
      if (!existingRouteIds.containsKey(key)) {
        newRoutes.putIfAbsent(key, () => route);
      }
    }

    final newPartners = <BackupPartner>[];
    final seenPartnerKeys = <String>{};
    for (final partner in data.partners) {
      final key = partnerKeyById[partner.id]!;
      if (!existingPartnerIds.containsKey(key) && seenPartnerKeys.add(key)) {
        newPartners.add(partner);
      }
    }

    final newTours = <BackupTour>[];
    var duplicateTours = 0;
    for (final tour in data.tours) {
      final key = _tourKey(
        routeKeyById[tour.routeId]!,
        formatBackupDate(tour.date),
        tour.style.databaseValue,
        tour.notes,
        [for (final partnerId in tour.partnerIds) partnerKeyById[partnerId]!],
      );
      if (seenTourKeys.add(key)) {
        newTours.add(tour);
      } else {
        duplicateTours++;
      }
    }

    return _ImportPlan(
      existingRouteIds: existingRouteIds,
      existingPartnerIds: existingPartnerIds,
      routeKeyById: routeKeyById,
      routeTargetById: routeTargetById,
      partnerKeyById: partnerKeyById,
      newRoutes: newRoutes,
      newPartners: newPartners,
      newTours: newTours,
      duplicateTours: duplicateTours,
    );
  }
}

class _ImportPlan {
  const _ImportPlan({
    required this.existingRouteIds,
    required this.existingPartnerIds,
    required this.routeKeyById,
    required this.routeTargetById,
    required this.partnerKeyById,
    required this.newRoutes,
    required this.newPartners,
    required this.newTours,
    required this.duplicateTours,
  });

  /// Keys from [_routeTarget] to database ids.
  final Map<String, int> existingRouteIds;
  final Map<String, int> existingPartnerIds;
  final Map<int, String> routeKeyById;
  final Map<int, String> routeTargetById;
  final Map<int, String> partnerKeyById;
  final Map<String, BackupRoute> newRoutes;
  final List<BackupPartner> newPartners;
  final List<BackupTour> newTours;
  final int duplicateTours;

  ImportPreview get preview => ImportPreview(
    newRoutes: newRoutes.length,
    newPartners: newPartners.length,
    newTours: newTours.length,
    duplicateTours: duplicateTours,
  );
}

String _routeKey(String name, String summit, String area) =>
    '$name\u0000$summit\u0000$area';

/// Matches a backup route to a database route: externalId first, else name.
String _routeTarget(BackupRoute route) => route.externalId != null
    ? _externalTarget(route.externalId!)
    : _nameTarget(_routeKey(route.name, route.summit, route.area));

String _externalTarget(String externalId) => 'e\u0003$externalId';

String _nameTarget(String routeKey) => 'n\u0003$routeKey';

String _partnerKey(String name) => name.trim().toLowerCase();

String _tourKey(
  String routeKey,
  String date,
  String style,
  String notes,
  Iterable<String> partnerKeys,
) {
  final names = partnerKeys.toSet().toList()..sort();
  return [routeKey, date, style, notes, names.join('\u0001')].join('\u0002');
}
