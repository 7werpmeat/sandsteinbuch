import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

void main() {
  testWidgets('app navigation opens every placeholder screen', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start'), findsWidgets);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.text('Wegesuche'), findsOneWidget);

    await tester.tap(find.text('Beispieldach'));
    await tester.pumpAndSettle();
    expect(find.text('Wegedetail'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Tourenbuch'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tour-add')));
    await tester.pumpAndSettle();
    expect(find.text('Tour eintragen'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    for (final tab in ['Übersicht', 'Grade', 'Gebiete', 'Partner']) {
      expect(find.text(tab), findsWidgets);
    }

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsWidgets);
    await _scrollTo(tester, find.text('Feedback'));
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    expect(find.text('Feedback'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Datenquelle und Lizenzen'));
    await tester.tap(find.text('Datenquelle und Lizenzen'));
    await tester.pumpAndSettle();
    expect(find.text('Datenquelle und Lizenzen'), findsWidgets);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsWidgets);
  });

  testWidgets('profile can switch the theme mode', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('de'), router: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Dunkel'));
    await tester.tap(find.text('Dunkel'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('English localization is available', (tester) async {
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: GipfelbuchApp(locale: const Locale('en'), router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.text('Route search'), findsOneWidget);
  });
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
