import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/backup/domain/backup_repository.dart';
import '../../features/log/domain/partner_repository.dart';
import '../../features/profile/domain/app_settings.dart';
import '../../features/profile/domain/settings_repository.dart';
import '../../features/log/domain/partner.dart';
import '../../features/log/domain/tour_book_entry.dart';
import '../../features/log/domain/tour_repository.dart';
import '../../features/routes/domain/climbing_route.dart';
import '../../features/routes/domain/route_import_formats.dart';
import '../../features/routes/domain/route_importer.dart';
import '../../features/routes/domain/route_repository.dart';
import '../../features/routes/domain/route_search_query.dart';
import '../db/app_database.dart';
import '../photos/photo_store.dart';
import 'local_backup_repository.dart';
import 'local_partner_repository.dart';
import 'local_route_import.dart';
import 'local_route_repository.dart';
import 'local_settings_repository.dart';
import 'local_tour_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => LocalRouteRepository(ref.watch(appDatabaseProvider)),
);

final routeOptionsProvider = FutureProvider<List<ClimbingRoute>>(
  (ref) => ref.watch(routeRepositoryProvider).getAllRoutes(),
);

final routeSearchResultsProvider = FutureProvider.autoDispose
    .family<List<ClimbingRoute>, RouteSearchQuery>(
      (ref, query) => ref.watch(routeRepositoryProvider).search(query),
    );

final routeAreasProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(routeRepositoryProvider).areas(),
);

final routeByIdProvider = FutureProvider.autoDispose
    .family<ClimbingRoute?, int>(
      (ref, routeId) =>
          ref.watch(routeRepositoryProvider).getRouteById(routeId),
    );

/// Photo folder beside the database; null for in-memory test databases.
final photoStoreProvider = FutureProvider<PhotoStore?>(
  (ref) => PhotoStore.forDatabase(ref.watch(appDatabaseProvider)),
);

final tourRepositoryProvider = Provider<TourRepository>(
  (ref) => LocalTourRepository(
    ref.watch(appDatabaseProvider),
    photos: ref.watch(photoStoreProvider).value,
  ),
);

final partnerRepositoryProvider = Provider<PartnerRepository>(
  (ref) => LocalPartnerRepository(ref.watch(appDatabaseProvider)),
);

final tourBookEntriesProvider = StreamProvider<List<TourBookEntry>>(
  (ref) => ref.watch(tourRepositoryProvider).watchAll(),
);

final tourBookEntryProvider = StreamProvider.family<TourBookEntry?, int>(
  (ref, tourId) => ref.watch(tourRepositoryProvider).watchById(tourId),
);

final partnersProvider = StreamProvider<List<Partner>>(
  (ref) => ref.watch(partnerRepositoryProvider).watchAll(),
);

final routeToursProvider = StreamProvider.autoDispose
    .family<List<TourBookEntry>, int>(
      (ref, routeId) => ref.watch(tourRepositoryProvider).watchByRoute(routeId),
    );

final watchlistProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(routeRepositoryProvider).watchWatchlist(),
);

/// Own ascents per route id, derived from the tour log.
final routeAscentCountsProvider = Provider<Map<int, int>>((ref) {
  final entries = ref.watch(tourBookEntriesProvider).value ?? const [];
  final counts = <int, int>{};
  for (final entry in entries) {
    counts.update(entry.tour.routeId, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts;
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(appDatabaseProvider)),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Tours per partner id, derived from the tour log.
final partnerTourCountsProvider = Provider<Map<int, int>>((ref) {
  final entries = ref.watch(tourBookEntriesProvider).value ?? const [];
  final counts = <int, int>{};
  for (final entry in entries) {
    for (final partner in entry.partners) {
      counts.update(partner.id, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return counts;
});

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => LocalBackupRepository(ref.watch(appDatabaseProvider)),
);

/// Sources of imported route data, for the attribution on the about page.
final routeSourcesProvider = FutureProvider<List<RouteSourceInfo>>(
  (ref) => loadRouteSources(ref.watch(appDatabaseProvider)),
);

/// Imports a route file (P08, debug builds only). Throws
/// [RouteImportException] with all issues; nothing is written then.
final routeFileImportProvider =
    Provider<
      Future<RouteImportResult> Function(String text, {required bool csv})
    >(
      (ref) => (text, {required csv}) async {
        final batch = (csv ? CsvRouteImporter() : JsonRouteImporter()).parse(
          text,
        );
        final result = await applyRouteImport(
          ref.read(appDatabaseProvider),
          batch,
        );
        ref
          ..invalidate(routeSourcesProvider)
          ..invalidate(routeAreasProvider)
          ..invalidate(routeOptionsProvider);
        return result;
      },
    );

/// Imports the locally bundled route file at app start, once per data
/// version (see [importBundledRoutes]). Null when there is nothing to import.
final bundledRouteImportProvider = FutureProvider<RouteImportResult?>((
  ref,
) async {
  final result = await importBundledRoutes(
    ref.read(appDatabaseProvider),
    () async {
      try {
        return await rootBundle.loadString(bundledRoutesAsset);
      } on Object {
        return null; // No private route file in this build.
      }
    },
  );
  if (result != null) {
    ref
      ..invalidate(routeSourcesProvider)
      ..invalidate(routeAreasProvider)
      ..invalidate(routeOptionsProvider)
      ..invalidate(routeSearchResultsProvider);
  }
  return result;
});
