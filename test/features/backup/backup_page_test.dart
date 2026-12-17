import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_backup_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/backup/domain/backup_data.dart';
import 'package:gipfelbuch/features/backup/presentation/backup_file_service.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';

class _FakeFiles implements BackupFileService {
  final saved = <String, String>{};
  String? toPick;

  @override
  Future<bool> save(String fileName, String text, String mimeType) async {
    saved[fileName] = text;
    return true;
  }

  @override
  Future<void> share(String fileName, String text, String mimeType) async {}

  @override
  Future<String?> pickJson() async => toPick;

  @override
  Future<({String text, String extension})?> pickText(
    List<String> extensions,
  ) async => toPick == null ? null : (text: toPick!, extension: 'json');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('saves JSON and CSV exports', (tester) async {
    final files = _FakeFiles();
    await _open(tester, files: files);

    await tester.tap(find.byKey(const Key('backup-json-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup-csv-save')));
    await tester.pumpAndSettle();

    final json = files.saved.entries.firstWhere((e) => e.key.endsWith('.json'));
    final csv = files.saved.entries.firstWhere((e) => e.key.endsWith('.csv'));
    expect(json.key, startsWith('gipfelbuch-backup-'));
    expect(decodeBackupJson(json.value).tours, hasLength(1));
    expect(
      csv.value,
      startsWith('date,route,summit,area,grade,style,partners,notes'),
    );
    expect(find.text('Datei gespeichert.'), findsOneWidget);
  });

  testWidgets('import shows a preview and writes after confirming', (
    tester,
  ) async {
    // Source device: one extra tour.
    final source = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(source.close);
    await tester.runAsync(() async {
      await LocalTourRepository(source).create(
        Tour(
          id: 0,
          routeId: 4,
          date: DateTime(2026, 5, 1),
          style: TourStyle.nachstieg,
          notes: 'Import',
        ),
      );
    });
    final text = (await tester.runAsync(
      () async =>
          encodeBackupJson(await LocalBackupRepository(source).exportData()),
    ))!;

    final files = _FakeFiles()..toPick = text;
    final database = await _open(tester, files: files);

    await tester.tap(find.byKey(const Key('backup-import')));
    await tester.pumpAndSettle();
    expect(find.text('Import prüfen'), findsOneWidget);
    expect(find.textContaining('1 neue Touren'), findsOneWidget);

    await tester.tap(find.byKey(const Key('backup-import-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('1 Tour importiert.'), findsOneWidget);
    final rows = await tester.runAsync(
      () => database.customSelect('SELECT * FROM tours').get(),
    );
    expect(rows, hasLength(2));
  });

  testWidgets('a foreign file is rejected without changes', (tester) async {
    final files = _FakeFiles()..toPick = '{"format":"other","version":1}';
    final database = await _open(tester, files: files);

    await tester.tap(find.byKey(const Key('backup-import')));
    await tester.pumpAndSettle();

    expect(
      find.text('Die Datei wurde nicht importiert: kein Sandsteinbuch-Backup.'),
      findsOneWidget,
    );
    final rows = await tester.runAsync(
      () => database.customSelect('SELECT * FROM tours').get(),
    );
    expect(rows, hasLength(1));
  });
}

Future<AppDatabase> _open(
  WidgetTester tester, {
  required _FakeFiles files,
}) async {
  final database = AppDatabase(
    seedSampleData: true,
    executor: NativeDatabase.memory(),
  );
  addTearDown(database.close);
  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        backupFileServiceProvider.overrideWithValue(files),
      ],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push('/backup'));
  await tester.pumpAndSettle();
  return database;
}
