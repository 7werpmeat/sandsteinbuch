import 'climbing_route.dart';
import 'route_search_query.dart';

abstract interface class RouteRepository {
  Future<List<ClimbingRoute>> getAllRoutes();

  Future<ClimbingRoute?> getRouteById(int routeId);

  Future<List<ClimbingRoute>> search(RouteSearchQuery query);

  /// Distinct areas, alphabetically.
  Future<List<String>> areas();

  /// Ids of routes on the watchlist; emits again after every change.
  Stream<Set<int>> watchWatchlist();

  Future<void> setWatched(int routeId, {required bool watched});

  /// Distinct grade texts present in the data, in Saxon scale order.
  Future<List<String>> grades();
}
