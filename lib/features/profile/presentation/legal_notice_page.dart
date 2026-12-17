import 'package:flutter/material.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/ui/adaptive.dart';

/// Provider identity (Impressum). Values are not translated. No postal
/// address on purpose (owner decision 2026-12-14, private use for now).
abstract final class LegalNotice {
  static const String name = 'Alexander Zimmer';
  static const String email = 'alexzimmer07@icloud.com';
  static const String email2 = 'alexmail.online@yandex.com';
}

/// Static legal notice (Impressum), readable offline.
class LegalNoticePage extends StatelessWidget {
  const LegalNoticePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const address = LegalNotice.name;
    final sections = [
      (l10n.legalNoticeProviderTitle, address),
      (
        l10n.legalNoticeContactTitle,
        '${l10n.legalNoticeEmailLabel}: ${LegalNotice.email}\n'
            '${l10n.legalNoticeEmailLabel}: ${LegalNotice.email2}',
      ),
      (l10n.legalNoticeResponsibleTitle, address),
    ];
    final theme = Theme.of(context);
    return AppPageScaffold(
      title: l10n.legalNoticeTitle,
      children: [
        for (final (title, body) in sections)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  SelectableText(body),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
