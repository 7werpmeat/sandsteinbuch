import 'package:flutter/material.dart';

import '../l10n/context_l10n.dart';

class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({required this.title, this.content, super.key});

  final String title;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.placeholderMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (content case final action?) ...[
                    const SizedBox(height: 24),
                    action,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
