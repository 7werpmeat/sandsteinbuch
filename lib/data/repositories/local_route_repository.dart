import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../../features/routes/domain/climbing_route.dart';
import '../../features/routes/domain/route_repository.dart';
import '../../features/routes/domain/route_search_query.dart';
import '../../features/routes/domain/saxon_grade.dart';

class LocalRouteRepository implements RouteRepository {
  const LocalRouteRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<ClimbingRoute>> getAllRoutes() async {
    final rows = await _database
        .customSelect('SELECT * FROM routes WHERE is_deleted = 0 ORDER BY id')
        .get();
    return [for (final row in rows) _mapRoute(row)];
  }

  @override
  Future<ClimbingRoute?> getRouteById(int routeId) async {
    final rows = await _database
        .customSelect(
          'SELECT * FROM routes WHERE id = ?',
          variables: [Variable.withInt(routeId)],
        )
        .get();
    return rows.isEmpty ? null : _mapRoute(rows.single);
  }

  // shortcut: filters in Dart over all rows; fine for seeds and a few thousand
  // SBB routes, move text/area filters into SQL if the dataset gets larger.
  @override
  Future<List<ClimbingRoute>> search(RouteSearchQuery query) async {
    final needle = query.text.trim().toLowerCase();
    final routes = (await getAllRoutes()).where((route) {
      if (needle.isNotEmpty &&
          !route.name.toLowerCase().contains(needle) &&
          !route.summit.toLowerCase().contains(needle)) {
        return false;
      }
      if (query.area != null && route.area != query.area) return false;
      if (query.minGrade == null && query.maxGrade == null) return true;
      final grade = SaxonGrade.tryParse(route.grade);
      if (grade == null) return false;
      if (query.minGrade != null && grade < query.minGrade!) return false;
      if (query.maxGrade != null && grade > query.maxGrade!) return false;
      return true;
    }).toList();

    int byName(ClimbingRoute a, ClimbingRoute b) {
      final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return name != 0
          ? name
          : a.summit.toLowerCase().compareTo(b.summit.toLowerCase());
    }

    routes.sort(switch (query.sort) {
      RouteSort.name => byName,
      RouteSort.grade => (a, b) {
        final grade = SaxonGrade.compareText(a.grade, b.grade);
        return grade != 0 ? grade : byName(a, b);
      },
    });
    return routes;
  }

  @override
  Stream<Set<int>> watchWatchlist() {
    return _database.watchQuery(() async {
      final rows = await _database
          .customSelect('SELECT route_id FROM watchlist')
          .get();
      return {for (final row in rows) row.read<int>('route_id')};
    }, tables: const {'watchlist'});
  }

  @override
  Future<void> setWatched(int routeId, {required bool watched}) async {
    await _database.customStatement(
      watched
          ? 'INSERT OR IGNORE INTO watchlist (route_id) VALUES (?)'
          : 'DELETE FROM watchlist WHERE route_id = ?',
      [routeId],
    );
    _database.notifyUpdates({const TableUpdate('watchlist')});
  }

  @override
  Future<List<String>> areas() async {
    final rows = await _database
        .customSelect(
          'SELECT DISTINCT area FROM routes WHERE is_deleted = 0 ORDER BY area',
        )
        .get();
    return [for (final row in rows) row.read<String>('area')];
  }

  @override
  Future<List<String>> grades() async {
    final rows = await _database
        .customSelect('SELECT DISTINCT grade FROM routes WHERE is_deleted = 0')
        .get();
    return [for (final row in rows) row.read<String>('grade')]
      ..sort(SaxonGrade.compareText);
  }

  ClimbingRoute _mapRoute(QueryRow row) {
    return ClimbingRoute(
      id: row.read<int>('id'),
      name: row.read<String>('name'),
      summit: row.read<String>('summit'),
      area: row.read<String>('area'),
      grade: row.read<String>('grade'),
      description: row.read<String>('description'),
      isSample: row.read<int>('is_sample') == 1,
    );
  }
}
