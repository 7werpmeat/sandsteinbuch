import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

void main() {
  testWidgets('route is required before a tour can be saved', (tester) async {
    await _openTourCreatePage(tester);

    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Bitte wähle einen Weg aus.'), findsOneWidget);
  });

  testWidgets('date is validated as a required field', (tester) async {
    await _openTourCreatePage(tester);
    final dateField = tester.state<FormFieldState<DateTime>>(
      find.byType(FormField<DateTime>),
    );
    dateField.didChange(null);

    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Bitte wähle ein Datum aus.'), findsOneWidget);
  });

  testWidgets('future dates are rejected by form validation', (tester) async {
    await _openTourCreatePage(tester);
    final dateField = tester.state<FormFieldState<DateTime>>(
      find.byType(FormField<DateTime>),
    );
    dateField.didChange(
      DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1)),
    );

    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Das Datum darf nicht in der Zukunft liegen.'),
      findsOneWidget,
    );
  });

  testWidgets('partner can be selected and a new partner added', (
    tester,
  ) async {
    await _openTourCreatePage(tester);

    await _scrollTo(tester, find.text('Beispielpartner'));
    await tester.tap(find.text('Beispielpartner'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('tour-add-partner-button')));
    await tester.tap(find.byKey(const Key('tour-add-partner-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-partner-name-field')),
      'Neuer Partner',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new-partner-save-button')));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Beispielpartner'));
    expect(_partnerTile(tester, 'Beispielpartner').value, isTrue);
    await _scrollTo(tester, find.text('Neuer Partner'));
    expect(_partnerTile(tester, 'Neuer Partner').value, isTrue);
  });

  testWidgets('new partner cannot be saved with a blank name', (tester) async {
    await _openTourCreatePage(tester);

    await _scrollTo(tester, find.byKey(const Key('tour-add-partner-button')));
    await tester.tap(find.byKey(const Key('tour-add-partner-button')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('new-partner-save-button')),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('selected partner is linked to a newly saved tour', (
    tester,
  ) async {
    final database = await _openTourCreatePage(tester);

    await tester.tap(find.byKey(const Key('tour-route-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beispielweg · Beispielgipfel').last);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Beispielpartner'));
    await tester.tap(find.text('Beispielpartner'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('tour-submit-button')));
    await tester.tap(find.byKey(const Key('tour-submit-button')));
    await tester.pumpAndSettle();

    final partners = await database.customSelect('''
          SELECT p.name
          FROM tour_partners tp
          INNER JOIN partners p ON p.id = tp.partner_id
          INNER JOIN tours t ON t.id = tp.tour_id
          WHERE t.id = (SELECT MAX(id) FROM tours)
          ORDER BY p.name
        ''').get();
    expect(partners.map((row) => row.read<String>('name')), [
      'Beispielpartner',
    ]);
  });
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

Future<AppDatabase> _openTourCreatePage(WidgetTester tester) async {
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
  await tester.tap(find.byIcon(Icons.book_outlined));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tour-add')));
  await tester.pumpAndSettle();
  return database;
}
