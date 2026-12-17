import 'package:flutter/cupertino.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/core/ui/adaptive.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
}

void main() {
  testWidgets('iPhone uses the floating glass tab bar', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(GlassTabBar),
        matching: find.byIcon(Icons.book_outlined),
      ),
    );
    await tester.pumpAndSettle();
    // Large and collapsed title both read 'Tourenbuch' (plus the tab label).
    expect(
      find.descendant(
        of: find.byType(CupertinoSliverNavigationBar),
        matching: find.text('Tourenbuch'),
      ),
      findsWidgets,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets(
    'Android, Windows and Linux phone width use the Material navigation bar',
    (tester) async {
      await _pumpApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('iPad keeps the glass tab bar and iOS large titles', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(820, 1180));

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(CupertinoSliverNavigationBar), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('iOS profile is a grouped list with a sliding theme control', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(GlassTabBar),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoListSection), findsWidgets);
    await _scrollTo(tester, find.text('Dunkel'));
    await tester.tap(find.text('Dunkel'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('Mac uses the sidebar rail with iOS-style large titles', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(GlassTabBar), findsNothing);
    expect(find.byType(CupertinoSliverNavigationBar), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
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
