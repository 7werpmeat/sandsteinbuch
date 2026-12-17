import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/presentation/tour_book_page.dart';

void main() {
  testWidgets('tour cards show the latest entry and its route details', (
    tester,
  ) async {
    final database = await _openTourBookPage(tester);
    final tourId = await _createTour(
      database,
      date: DateTime(2026, 3, 5),
      style: TourStyle.rotpunkt,
      partnerIds: [1],
    );
    await tester.pumpAndSettle();

    final cards = tester.widgetList<Card>(find.byType(Card)).toList();
    final newestCard = find.byKey(ValueKey('tour-book-card-$tourId'));
    expect(cards.map((card) => card.key), [
      ValueKey('tour-book-card-$tourId'),
      const ValueKey('tour-book-card-1'),
    ]);
    expect(
      _cardText(newestCard, 'Beispielweg · Beispielgipfel'),
      findsOneWidget,
    );
    expect(_cardText(newestCard, 'Beispielgebiet'), findsOneWidget);
    expect(_cardText(newestCard, 'III'), findsOneWidget);
    expect(_cardText(newestCard, 'Rotpunkt'), findsOneWidget);
    final date = MaterialLocalizations.of(
      tester.element(find.byType(TourBookPage)),
    ).formatMediumDate(DateTime(2026, 3, 5));
    expect(_cardText(newestCard, '$date · Beispielpartner'), findsOneWidget);
  });

  testWidgets('year and style chips filter, count and can be cleared', (
    tester,
  ) async {
    final database = await _openTourBookPage(tester);
    await _createTour(
      database,
      date: DateTime(2026, 3, 5),
      style: TourStyle.rotpunkt,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 Touren'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-year-2026')));
    await tester.pumpAndSettle();
    expect(find.text('1 Tour in 2026'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-style-rotpunkt')));
    await tester.pumpAndSettle();
    expect(find.text('1 Tour in 2026'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-style-vorstieg')));
    await tester.pumpAndSettle();
    expect(find.text('Keine Touren entsprechen den Filtern.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tour-clear-filters')));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.text('2 Touren'), findsOneWidget);
  });

  testWidgets('tapping a selected year chip again clears the year filter', (
    tester,
  ) async {
    await _openTourBookPage(tester);
    await tester.tap(find.byKey(const ValueKey('tour-year-2025')));
    await tester.pumpAndSettle();
    expect(find.text('1 Tour in 2025'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-year-2025')));
    await tester.pumpAndSettle();
    expect(find.text('1 Tour'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('empty state appears when there are no tours', (tester) async {
    await _openTourBookPage(tester, removeSeedTour: true);

    expect(find.text('Noch keine Touren eingetragen.'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    expect(find.text('Tour eintragen'), findsOneWidget);
  });

  testWidgets('editing a tour saves changed fields and keeps its partner', (
    tester,
  ) async {
    final database = await _openTourBookPage(tester);
    final tourId = await _createTour(
      database,
      date: DateTime(2026, 3, 5),
      style: TourStyle.rotpunkt,
      notes: 'Ursprüngliche Notiz',
      partnerIds: [1],
    );
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.byKey(ValueKey('tour-edit-$tourId')));
    await tester.tap(find.byKey(ValueKey('tour-edit-$tourId')));
    await tester.pumpAndSettle();
    expect(find.text('Tour bearbeiten'), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('tour-style-field')));
    await tester.tap(find.byKey(const Key('tour-style-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alleingang').last);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Beispielpartner'));
    expect(_partnerTile(tester, 'Beispielpartner').value, isTrue);
    await _scrollTo(tester, find.byKey(const Key('tour-notes-field')));
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('tour-notes-field')))
          .controller!
          .text,
      'Ursprüngliche Notiz',
    );
    await tester.enterText(
      find.byKey(const Key('tour-notes-field')),
      'Aktualisierte Notiz',
    );
    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    final savedTour = await database
        .customSelect(
          'SELECT style, notes FROM tours WHERE id = ?',
          variables: [Variable.withInt(tourId)],
        )
        .getSingle();
    final partnerLinks = await database
        .customSelect(
          'SELECT * FROM tour_partners WHERE tour_id = ? AND partner_id = 1',
          variables: [Variable.withInt(tourId)],
        )
        .get();
    expect(savedTour.read<String>('style'), 'Alleingang');
    expect(savedTour.read<String>('notes'), 'Aktualisierte Notiz');
    expect(partnerLinks, hasLength(1));
  });

  testWidgets('deleting a tour asks first and supports cancellation', (
    tester,
  ) async {
    await _openTourBookPage(tester);

    await _scrollTo(tester, find.byKey(const ValueKey('tour-delete-1')));
    await tester.tap(find.byKey(const ValueKey('tour-delete-1')));
    await tester.pumpAndSettle();
    expect(
      find.text('Möchtest du diese Tour wirklich löschen?'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('tour-delete-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tour-book-card-1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-delete-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tour-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Noch keine Touren eingetragen.'), findsOneWidget);
    expect(find.byKey(const ValueKey('tour-book-card-1')), findsNothing);
  });
}

Finder _cardText(Finder card, String text) {
  return find.descendant(of: card, matching: find.text(text));
}

Future<AppDatabase> _openTourBookPage(
  WidgetTester tester, {
  bool removeSeedTour = false,
}) async {
  final database = AppDatabase(
    seedSampleData: true,
    executor: NativeDatabase.memory(),
  );
  addTearDown(database.close);
  if (removeSeedTour) await LocalTourRepository(database).delete(1);

  final router = AppRouter.createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.book_outlined));
  await tester.pumpAndSettle();
  return database;
}

Future<int> _createTour(
  AppDatabase database, {
  required DateTime date,
  required TourStyle style,
  String notes = '',
  List<int> partnerIds = const [],
}) async {
  final route = (await LocalRouteRepository(database).getAllRoutes()).first;
  return LocalTourRepository(database).create(
    Tour(id: 0, routeId: route.id, date: date, style: style, notes: notes),
    partnerIds: partnerIds,
  );
}

CheckboxListTile _partnerTile(WidgetTester tester, String name) {
  return tester.widget<CheckboxListTile>(
    find.widgetWithText(CheckboxListTile, name),
  );
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).last,
    );
  } else {
    await tester.ensureVisible(finder);
  }
}
