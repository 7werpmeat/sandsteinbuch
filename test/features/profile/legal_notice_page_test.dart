import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/core/l10n/generated/app_localizations.dart';
import 'package:gipfelbuch/features/profile/presentation/legal_notice_page.dart';

void main() {
  testWidgets(
    'legal notice shows provider and both emails, no address offline',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LegalNoticePage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Impressum'), findsWidgets);
      expect(find.text('Angaben gemäß § 5 DDG'), findsOneWidget);
      expect(find.textContaining('Leeraue'), findsNothing);
      expect(find.textContaining('alexzimmer07@icloud.com'), findsOneWidget);
      expect(find.textContaining('alexmail.online@yandex.com'), findsOneWidget);
    },
  );
}
