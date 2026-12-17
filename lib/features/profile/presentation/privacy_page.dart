import 'package:flutter/material.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/ui/adaptive.dart';

/// Static privacy statement (P09). Mirrors what the app actually does.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = [
      (Icons.phone_iphone, l10n.privacyLocalTitle, l10n.privacyLocal),
      (
        Icons.visibility_off_outlined,
        l10n.privacyNoAccountTitle,
        l10n.privacyNoAccount,
      ),
      (Icons.wifi_off, l10n.privacyNetworkTitle, l10n.privacyNetwork),
      (Icons.backup_outlined, l10n.privacyDeleteTitle, l10n.privacyDelete),
    ];
    final theme = Theme.of(context);
    return AppPageScaffold(
      title: l10n.privacyTitle,
      children: [
        for (final (icon, title, body) in sections)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
