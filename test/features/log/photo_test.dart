import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryRow, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/photos/photo_store.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/presentation/photo_picker.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final jpeg = Uint8List.fromList(List.filled(64, 7));

  late Directory dir;
  late PhotoStore store;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('gipfelbuch-photos');
    store = PhotoStore(Directory('${dir.path}/photos'));
  });
  tearDown(() => dir.delete(recursive: true));

  Tour tour(int id, String? photo) => Tour(
    id: id,
    routeId: 1,
    date: DateTime(2026, 5, 1),
    style: TourStyle.vorstieg,
    notes: '',
    photoPath: photo,
  );

  test('deleting a tour removes its photo file', () async {
    final db = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(db.close);
    final repo = LocalTourRepository(db, photos: store);
    final name = await store.save(jpeg);
    final id = await repo.create(tour(0, name));
    expect(store.resolve(name)!.existsSync(), isTrue);

    await repo.delete(id);
    expect(store.resolve(name)!.existsSync(), isFalse);
  });

  test('replacing or removing a photo deletes the old file only', () async {
    final db = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(db.close);
    final repo = LocalTourRepository(db, photos: store);
    final first = await store.save(jpeg);
    final id = await repo.create(tour(0, first));

    await repo.update(tour(id, first)); // unchanged
    expect(store.resolve(first)!.existsSync(), isTrue);

    final second = await store.save(jpeg);
    await repo.update(tour(id, second));
    expect(store.resolve(first)!.existsSync(), isFalse);
    expect(store.resolve(second)!.existsSync(), isTrue);

    await repo.update(tour(id, null));
    expect(store.resolve(second)!.existsSync(), isFalse);
  });

  test('store rejects oversized photos and path tricks', () async {
    expect(
      () => store.save(Uint8List(PhotoStore.maxBytes + 1)),
      throwsArgumentError,
    );
    expect(() => store.save(Uint8List(0)), throwsArgumentError);
    expect(store.resolve('../evil.jpg'), isNull);
    expect(store.resolve('a/b.jpg'), isNull);
    expect(store.resolve('..'), isNull);
    final name = await store.save(jpeg, extension: '../x');
    expect(name, endsWith('.jpg'));
  });

  testWidgets('a picked photo is saved with the new tour', (tester) async {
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
          photoStoreProvider.overrideWith((ref) async => store),
          cameraAvailableProvider.overrideWithValue(false),
          photoPickerProvider.overrideWithValue(
            ({required camera}) async => (bytes: jpeg, extension: 'jpg'),
          ),
        ],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/tours/new?routeId=1'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tour-photo-camera')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('tour-photo-gallery')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('tour-photo-gallery')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-photo-preview')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('tour-submit-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    // Saving writes a real file; give real I/O time until the tour exists.
    List<QueryRow>? rows;
    for (var i = 0; i < 40 && (rows?.length ?? 0) < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      rows = await tester.runAsync(
        () => db.customSelect('SELECT photo_path FROM tours ORDER BY id').get(),
      );
    }
    await tester.pumpAndSettle();
    expect(rows, hasLength(2));
    final name = rows!.last.readNullable<String>('photo_path');
    expect(name, isNotNull);
    expect(store.resolve(name)!.existsSync(), isTrue);
  });
}
