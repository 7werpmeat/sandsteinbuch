import 'dart:async';
import 'dart:io';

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
import 'package:gipfelbuch/features/profile/presentation/about_page.dart';

class _Files implements BackupFileService {
  _Files(this.text, this.extension);
  final String text;
  final String extension;

  @override
  Future<({String text, String extension})?> pickText(List<String> e) async =>
      (text: text, extension: extension);
  @override
  Future<String?> pickJson() async => null;
  @override
  Future<bool> save(String a, String b, String c) async => false;
  @override
  Future<void> share(String a, String b, String c) async {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<AppDatabase> open(
    WidgetTester tester,
    BackupFileService files, {
    List<Uri>? opened,
  }) async {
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
          backupFileServiceProvider.overrideWithValue(files),
          urlLauncherProvider.overrideWithValue((uri) async {
            opened?.add(uri);
            return true;
          }),
        ],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/about'));
    await tester.pumpAndSettle();
    return db;
  }

  testWidgets('debug import adds routes and shows the source', (tester) async {
    final text = File('test/fixtures/routes_v1.json').readAsStringSync();
    await open(tester, _Files(text, 'json'));
    expect(
      find.text(
        'Noch keine echten Wegedaten importiert. Alle Wege sind erfundene Beispiele.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('debug-import-routes')));
    await tester.pumpAndSettle();

    expect(find.textContaining('5 neu'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('route-source-Testquelle')),
      findsOneWidget,
    );
  });

  testWidgets('source code tile opens the public repository', (tester) async {
    final opened = <Uri>[];
    await open(tester, _Files('', 'json'), opened: opened);

    final tile = find.byKey(const Key('open-repo'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse(sourceCodeUrl)]);
  });

  testWidgets('a broken route file is rejected with its first line', (
    tester,
  ) async {
    final text = File('test/fixtures/routes_broken.csv').readAsStringSync();
    final db = await open(tester, _Files(text, 'csv'));
    final before = await tester.runAsync(
      () => db.customSelect('SELECT * FROM routes').get(),
    );

    await tester.tap(find.byKey(const Key('debug-import-routes')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Import abgebrochen, nichts geändert.'),
      findsOneWidget,
    );
    final after = await tester.runAsync(
      () => db.customSelect('SELECT * FROM routes').get(),
    );
    expect(after!.length, before!.length);
  });
}
