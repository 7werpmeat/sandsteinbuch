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
import 'package:gipfelbuch/features/backup/presentation/backup_file_service.dart';

/// P09-A4: when the data layer fails, every page shows a message (and a
/// retry where it makes sense) instead of crashing.
class _FailingFiles implements BackupFileService {
  @override
  Future<bool> save(String a, String b, String c) => throw Exception('disk');
  @override
  Future<void> share(String a, String b, String c) => throw Exception('share');
  @override
  Future<String?> pickJson() => throw Exception('pick');
  @override
  Future<({String text, String extension})?> pickText(List<String> e) =>
      throw Exception('pick');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> open(WidgetTester tester, String path) async {
    final db = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(db.close);
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          tourBookEntriesProvider.overrideWith(
            (ref) => Stream.error(Exception('db broken')),
          ),
          routeSearchResultsProvider.overrideWith(
            (ref, query) => Future.error(Exception('db broken')),
          ),
          routeByIdProvider.overrideWith(
            (ref, id) => Future.error(Exception('db broken')),
          ),
          settingsProvider.overrideWith(
            (ref) => Stream.error(Exception('db broken')),
          ),
          backupFileServiceProvider.overrideWithValue(_FailingFiles()),
        ],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    if (path != '/') {
      unawaited(router.push(path));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('start shows load error with retry', (tester) async {
    await open(tester, '/');
    expect(
      find.text('Die Übersicht konnte nicht geladen werden.'),
      findsOneWidget,
    );
    expect(find.text('Erneut versuchen'), findsOneWidget);
  });

  testWidgets('tour book shows load error with retry', (tester) async {
    await open(tester, '/tours');
    expect(find.text('Touren konnten nicht geladen werden.'), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);
  });

  testWidgets('statistics shows load error with retry', (tester) async {
    await open(tester, '/statistics');
    expect(find.text('Touren konnten nicht geladen werden.'), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);
  });

  testWidgets('search shows load error with retry', (tester) async {
    await open(tester, '/search');
    expect(find.text('Wege konnten nicht geladen werden.'), findsOneWidget);
    expect(find.text('Erneut versuchen'), findsOneWidget);
  });

  testWidgets('route detail shows not found on error', (tester) async {
    await open(tester, '/routes/1');
    expect(find.text('Dieser Weg wurde nicht gefunden.'), findsOneWidget);
  });

  testWidgets('profile falls back to defaults', (tester) async {
    await open(tester, '/profile');
    expect(find.text('Dein Name'), findsOneWidget);
  });

  testWidgets('backup reports failed save without crashing', (tester) async {
    await open(tester, '/backup');
    await tester.tap(find.byKey(const Key('backup-json-save')));
    await tester.pumpAndSettle();
    expect(
      find.text('Aktion fehlgeschlagen. Es wurde nichts geändert.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('backup-import')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('Aktion fehlgeschlagen. Es wurde nichts geändert.'),
      findsOneWidget,
    );
  });
}
