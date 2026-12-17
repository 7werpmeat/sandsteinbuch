import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/app.dart';
import 'package:gipfelbuch/core/router/app_router.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/repository_providers.dart';
import 'package:gipfelbuch/features/feedback/domain/feedback_message.dart';
import 'package:gipfelbuch/features/feedback/presentation/feedback_page.dart';

void main() {
  group('FeedbackMessage', () {
    test('cannot be sent without a non-blank message', () {
      for (final text in ['', '   ', '\n']) {
        expect(
          FeedbackMessage(
            category: FeedbackCategory.bug,
            message: text,
          ).canSend,
          isFalse,
        );
      }
      expect(
        const FeedbackMessage(
          category: FeedbackCategory.bug,
          message: 'x',
        ).canSend,
        isTrue,
      );
    });

    test('body contains device info only when given', () {
      String rating(int n) => 'R$n';
      String device(String i) => 'D:$i';
      const without = FeedbackMessage(
        category: FeedbackCategory.idea,
        message: ' Hallo ',
        rating: 4,
      );
      const with_ = FeedbackMessage(
        category: FeedbackCategory.idea,
        message: 'Hallo',
        deviceInfo: 'iOS 27',
      );
      expect(
        without.body(ratingLine: rating, deviceLine: device),
        'Hallo\n\nR4',
      );
      expect(
        with_.body(ratingLine: rating, deviceLine: device),
        'Hallo\n\nD:iOS 27',
      );
    });

    test('mailto is null without recipient and encodes spaces', () {
      const m = FeedbackMessage(category: FeedbackCategory.other, message: 'a');
      expect(m.mailto(subject: 's', body: 'b', recipient: ''), isNull);
      expect(
        m
            .mailto(subject: 'Ein Test', body: 'a b', recipient: 'x@y.de')
            .toString(),
        'mailto:x@y.de?subject=Ein%20Test&body=a%20b',
      );
    });
  });

  testWidgets('send button stays disabled without a message', (tester) async {
    await _open(tester);
    expect(_sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('feedback-message')), '   ');
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('feedback-message')), 'Toll');
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('device info is off by default and only added when on', (
    tester,
  ) async {
    final clipboard = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _open(tester);

    final toggle = find.byKey(const Key('feedback-device-info'));
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

    await tester.enterText(find.byKey(const Key('feedback-message')), 'Toll');
    await tester.pump();
    await _tapSend(tester);
    expect(clipboard.last, 'Toll');

    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();
    await _tapSend(tester);
    expect(clipboard.last, 'Toll\n\nGerät: TEST-DEVICE');
  });
}

FilledButton _sendButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(const Key('feedback-send')));

Future<void> _tapSend(WidgetTester tester) async {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .clearSnackBars();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('feedback-send')));
  await tester.tap(find.byKey(const Key('feedback-send')));
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) async {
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
        deviceInfoProvider.overrideWithValue('TEST-DEVICE'),
      ],
      child: GipfelbuchApp(locale: const Locale('de'), router: router),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(router.push('/feedback'));
  await tester.pumpAndSettle();
}
