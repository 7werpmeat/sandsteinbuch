import 'package:drift/drift.dart';

import '../../features/log/domain/partner.dart';
import '../../features/log/domain/tour.dart';
import '../../features/log/domain/tour_book_entry.dart';
import '../../features/log/domain/tour_repository.dart';
import '../../features/routes/domain/climbing_route.dart';
import '../db/app_database.dart';
import '../photos/photo_store.dart';

class LocalTourRepository implements TourRepository {
  const LocalTourRepository(this._database, {this.photos});

  final AppDatabase _database;

  /// Removes photo files that are no longer referenced (P09-A3).
  final PhotoStore? photos;

  static const _watchTables = {'tours', 'routes', 'partners', 'tour_partners'};

  @override
  Stream<List<TourBookEntry>> watchAll() {
    return _database.watchQuery(_loadAllEntries, tables: _watchTables);
  }

  @override
  Stream<TourBookEntry?> watchById(int tourId) {
    return _database
        .watchQuery(() => _loadEntries(tourId: tourId), tables: _watchTables)
        .map((entries) => entries.isEmpty ? null : entries.single);
  }

  @override
  Stream<List<TourBookEntry>> watchByRoute(int routeId) {
    return watchAll().map(
      (entries) => [
        for (final entry in entries)
          if (entry.tour.routeId == routeId) entry,
      ],
    );
  }

  @override
  Future<int> create(Tour tour, {List<int> partnerIds = const []}) async {
    final id = await _database.transaction(() async {
      final tourId = await _database.customInsert('''
        INSERT INTO tours (route_id, date, style, notes, photo_path)
        VALUES (?, ?, ?, ?, ?)
        ''', variables: _tourVariables(tour));
      await _replacePartners(tourId, partnerIds);
      return tourId;
    });
    _notifyTourChanges();
    return id;
  }

  @override
  Future<void> update(Tour tour, {List<int> partnerIds = const []}) async {
    final oldPhoto = await _photoOf(tour.id);
    await _database.transaction(() async {
      final updatedRows = await _database.customUpdate(
        '''
        UPDATE tours
        SET route_id = ?, date = ?, style = ?, notes = ?, photo_path = ?
        WHERE id = ?
        ''',
        variables: [..._tourVariables(tour), Variable.withInt(tour.id)],
      );
      if (updatedRows == 0) {
        throw StateError('Tour ${tour.id} does not exist.');
      }
      await _replacePartners(tour.id, partnerIds);
    });
    _notifyTourChanges();
    if (oldPhoto != null && oldPhoto != tour.photoPath) {
      await photos?.delete(oldPhoto);
    }
  }

  @override
  Future<void> delete(int tourId) async {
    final photo = await _photoOf(tourId);
    await _database.customUpdate(
      'DELETE FROM tours WHERE id = ?',
      variables: [Variable.withInt(tourId)],
    );
    _notifyTourChanges();
    // File after the row: a failed delete never leaves a dangling reference.
    await photos?.delete(photo);
  }

  Future<String?> _photoOf(int tourId) async {
    final rows = await _database
        .customSelect(
          'SELECT photo_path FROM tours WHERE id = ?',
          variables: [Variable.withInt(tourId)],
        )
        .get();
    return rows.isEmpty ? null : rows.single.readNullable<String>('photo_path');
  }

  Future<List<TourBookEntry>> _loadAllEntries() => _loadEntries();

  Future<List<TourBookEntry>> _loadEntries({int? tourId}) async {
    final rows = await _database.customSelect(
      '''
      SELECT
        t.id AS tour_id,
        t.route_id AS tour_route_id,
        t.date AS tour_date,
        t.style AS tour_style,
        t.notes AS tour_notes,
        t.photo_path AS tour_photo_path,
        r.id AS route_id,
        r.name AS route_name,
        r.summit AS route_summit,
        r.area AS route_area,
        r.grade AS route_grade,
        r.description AS route_description,
        r.is_sample AS route_is_sample,
        p.id AS partner_id,
        p.name AS partner_name
      FROM tours t
      INNER JOIN routes r ON r.id = t.route_id
      LEFT JOIN tour_partners tp ON tp.tour_id = t.id
      LEFT JOIN partners p ON p.id = tp.partner_id
      ${tourId == null ? '' : 'WHERE t.id = ?'}
      ORDER BY t.date DESC, t.id DESC, p.name
      ''',
      variables: tourId == null ? const [] : [Variable.withInt(tourId)],
    ).get();

    final entries = <int, _TourBookEntryBuilder>{};
    for (final row in rows) {
      final id = row.read<int>('tour_id');
      final entry = entries.putIfAbsent(id, () {
        return _TourBookEntryBuilder(
          tour: Tour(
            id: id,
            routeId: row.read<int>('tour_route_id'),
            date: DateTime.parse(row.read<String>('tour_date')),
            style: TourStyle.fromDatabase(row.read<String>('tour_style')),
            notes: row.read<String>('tour_notes'),
            photoPath: row.readNullable<String>('tour_photo_path'),
          ),
          route: ClimbingRoute(
            id: row.read<int>('route_id'),
            name: row.read<String>('route_name'),
            summit: row.read<String>('route_summit'),
            area: row.read<String>('route_area'),
            grade: row.read<String>('route_grade'),
            description: row.read<String>('route_description'),
            isSample: row.read<int>('route_is_sample') == 1,
          ),
        );
      });

      final partnerId = row.readNullable<int>('partner_id');
      if (partnerId != null) {
        entry.partners.add(
          Partner(id: partnerId, name: row.read<String>('partner_name')),
        );
      }
    }

    return [
      for (final entry in entries.values)
        TourBookEntry(
          tour: entry.tour,
          route: entry.route,
          partners: List.unmodifiable(entry.partners),
        ),
    ];
  }

  List<Variable<Object>> _tourVariables(Tour tour) {
    return [
      Variable.withInt(tour.routeId),
      Variable.withString(tour.date.toIso8601String().split('T').first),
      Variable.withString(tour.style.databaseValue),
      Variable.withString(tour.notes),
      Variable<String>(tour.photoPath),
    ];
  }

  Future<void> _replacePartners(int tourId, List<int> partnerIds) async {
    await _database.customUpdate(
      'DELETE FROM tour_partners WHERE tour_id = ?',
      variables: [Variable.withInt(tourId)],
    );
    for (final partnerId in partnerIds.toSet()) {
      await _database.customInsert(
        'INSERT INTO tour_partners (tour_id, partner_id) VALUES (?, ?)',
        variables: [Variable.withInt(tourId), Variable.withInt(partnerId)],
      );
    }
  }

  void _notifyTourChanges() {
    _database.notifyUpdates({
      const TableUpdate('tours'),
      const TableUpdate('tour_partners'),
    });
  }
}

class _TourBookEntryBuilder {
  _TourBookEntryBuilder({required this.tour, required this.route});

  final Tour tour;
  final ClimbingRoute route;
  final List<Partner> partners = [];
}
