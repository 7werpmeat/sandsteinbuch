import 'dart:async';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/core/router/route_paths.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';

/// Returns the concrete path to open, after seeding any data the page needs.
typedef PagePathFor = Future<String> Function(AppDatabase database);

/// Every page of the router, keyed by its path pattern. The coverage guard
/// test below fails when a router page is missing here.
final Map<String, PagePathFor> pages = {
  '/login': (_) async => RoutePaths.login,
  '/': (_) async => RoutePaths.start,
  '/search': (_) async => RoutePaths.search,
  '/tours': (_) async => RoutePaths.tours,
  '/statistics': (_) async => RoutePaths.statistics,
  '/profile': (_) async => RoutePaths.profile,
  '/routes/:routeId': (database) async =>
      RoutePaths.routeDetailsPath(await _seedRoute(database)),
  '/tours/new': (_) async => RoutePaths.createTour,
  '/tours/:tourId/edit': (database) async {
    final routeId = await _seedRoute(database);
    final tourId = await LocalTourRepository(database).create(
      Tour(
        id: 0,
        routeId: routeId,
        date: DateTime(2026, 11, 1),
        style: TourStyle.vorstieg,
        notes: 'Accessibility check tour',
      ),
    );
    return RoutePaths.editTourPath(tourId);
  },
  '/feedback': (_) async => RoutePaths.feedback,
  '/about': (_) async => RoutePaths.about,
  '/backup': (_) async => RoutePaths.backup,
  '/privacy': (_) async => RoutePaths.privacy,
  '/legal-notice': (_) async => RoutePaths.legalNotice,
};

/// Inserts one user route (not a sample route) and returns its id.
Future<int> _seedRoute(AppDatabase database) => database.customInsert(
  '''
  INSERT INTO routes
    (name, summit, area, grade, description, is_sample)
  VALUES (?, ?, ?, ?, ?, 0)
  ''',
  variables: [
    Variable.withString('Accessibility check route'),
    Variable.withString('Accessibility check summit'),
    Variable.withString('Accessibility check area'),
    Variable.withString('III'),
    Variable.withString('Test route, no real data.'),
  ],
);

/// Path patterns of every page in the router, including shell branches.
Iterable<String> _routerPaths(List<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) yield route.path;
    if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        yield* _routerPaths(branch.routes);
      }
    } else {
      yield* _routerPaths(route.routes);
    }
  }
}

/// WCAG 2.1 AA checks (AGENTS.md section 5) for every page at phone size.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final guidelines = <String, AccessibilityGuideline>{
    'android tap target': androidTapTargetGuideline,
    'iOS tap target': iOSTapTargetGuideline,
    'labeled tap target': labeledTapTargetGuideline,
    'text contrast': textContrastGuideline,
  };

  test('coverage guard: every router page is in the accessibility check', () {
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    final routerPages = _routerPaths(router.configuration.routes).toSet();
    final missing = routerPages.difference(pages.keys.toSet());
    final stale = pages.keys.toSet().difference(routerPages);
    expect(
      missing,
      isEmpty,
      reason:
          'Page(s) missing from the accessibility check: ${missing.join(', ')}. '
          'Add them to `pages` in test/quality/accessibility_guidelines_test.dart.',
    );
    expect(
      stale,
      isEmpty,
      reason:
          'Entries in `pages` that the router does not define: ${stale.join(', ')}.',
    );
  });

  for (final page in pages.entries) {
    for (final guideline in guidelines.entries) {
      testWidgets('${page.key}: ${guideline.key}', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final database = AppDatabase(
          seedSampleData: true,
          executor: NativeDatabase.memory(),
        );
        addTearDown(database.close);
        final path = (await tester.runAsync(() => page.value(database)))!;
        final router = AppRouter.createRouter();
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(database)],
            child: GipfelbuchApp(locale: const Locale('de'), router: router),
          ),
        );
        await tester.pumpAndSettle();
        if (path != RoutePaths.start) {
          unawaited(router.push(path));
          await tester.pumpAndSettle();
        }

        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(guideline.value));
        handle.dispose();
      });
    }
  }
}
