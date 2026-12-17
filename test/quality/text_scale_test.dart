import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

/// P09-A2: main pages render at 200 % text size without overflow.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const pages = {
    'start': '/',
    'search': '/search',
    'route detail': '/routes/1',
    'tour book': '/tours',
    'statistics': '/statistics',
    'profile': '/profile',
    'tour form': '/tours/new',
    'feedback': '/feedback',
    'backup': '/backup',
    'about': '/about',
    'privacy': '/privacy',
    'legal notice': '/legal-notice',
  };

  {
    for (final MapEntry(key: name, value: path) in pages.entries) {
      testWidgets(
        '$name at 2.0 text scale',
        variant: TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 2.0;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final database = AppDatabase(
            seedSampleData: true,
            executor: NativeDatabase.memory(),
          );
          addTearDown(database.close);
          final router = AppRouter.createRouter();
          addTearDown(router.dispose);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [appDatabaseProvider.overrideWithValue(database)],
              child: GipfelbuchApp(locale: const Locale('de'), router: router),
            ),
          );
          await tester.pumpAndSettle();
          if (path != '/') {
            unawaited(router.push(path));
            await tester.pumpAndSettle();
          }

          _expectNoError(tester);
          // Scroll the main page to the end; overflows would throw while laying out.
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isNotEmpty) {
            await tester.fling(scrollables.first, const Offset(0, -3000), 3000);
            await tester.pumpAndSettle();
          }
          _expectNoError(tester);
        },
      );
    }
  }
}

/// Fails with the overflowing widget's location in the message.
void _expectNoError(WidgetTester tester) {
  final error = tester.takeException();
  if (error is FlutterError) {
    fail(error.diagnostics.map((d) => d.toString()).join('\n'));
  }
  expect(error, isNull);
}
