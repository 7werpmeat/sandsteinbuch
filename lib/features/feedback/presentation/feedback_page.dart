import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/ui/adaptive.dart';
import '../domain/feedback_message.dart';

/// Opens a mail draft; returns false when no mail app could be opened.
typedef MailLauncher = Future<bool> Function(Uri uri);

final mailLauncherProvider = Provider<MailLauncher>(
  (ref) =>
      (uri) => launchUrl(uri),
);

/// Version and OS only; nothing personal (I15).
final deviceInfoProvider = Provider<String>(
  (ref) =>
      'Sandsteinbuch ${const String.fromEnvironment('FLUTTER_BUILD_NAME', defaultValue: 'dev')}'
      ' · ${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
);

class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final _message = TextEditingController();
  FeedbackCategory _category = FeedbackCategory.idea;
  int? _rating;
  bool _attachDevice = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  FeedbackMessage get _draft => FeedbackMessage(
    category: _category,
    message: _message.text,
    rating: _rating,
    deviceInfo: _attachDevice ? ref.read(deviceInfoProvider) : null,
  );

  Future<void> _send() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final draft = _draft;
    if (!draft.canSend) return;
    final body = draft.body(
      ratingLine: l10n.feedbackBodyRating,
      deviceLine: l10n.feedbackBodyDevice,
    );
    final uri = draft.mailto(
      subject: l10n.feedbackSubject(_categoryLabel(l10n, _category)),
      body: body,
    );
    if (uri != null && await ref.read(mailLauncherProvider)(uri)) return;

    await Clipboard.setData(ClipboardData(text: body));
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          uri == null ? l10n.feedbackCopied : l10n.feedbackMailFallback,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canSend = _draft.canSend;

    return AppPageScaffold(
      title: l10n.feedbackTitle,
      children: [
        Text(l10n.feedbackIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        Text(l10n.feedbackCategoryLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in FeedbackCategory.values)
              ChoiceChip(
                key: ValueKey('feedback-category-${category.name}'),
                label: Text(_categoryLabel(l10n, category)),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('feedback-message'),
          controller: _message,
          minLines: 4,
          maxLines: 10,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: '${l10n.feedbackMessageLabel} *',
            hintText: l10n.feedbackMessageHint,
            alignLabelWithHint: true,
            errorText: _message.text.isNotEmpty && !canSend
                ? l10n.feedbackMessageRequired
                : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.feedbackRatingLabel, style: theme.textTheme.titleSmall),
        Row(
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                key: ValueKey('feedback-star-$star'),
                tooltip: l10n.feedbackRatingStar(star),
                iconSize: 32,
                color: theme.colorScheme.secondary,
                icon: Icon(
                  (_rating ?? 0) >= star ? Icons.star : Icons.star_border,
                ),
                // Tapping the current rating again clears it.
                onPressed: () =>
                    setState(() => _rating = _rating == star ? null : star),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: SwitchListTile.adaptive(
            key: const Key('feedback-device-info'),
            title: Text(l10n.feedbackDeviceInfo),
            subtitle: Text(
              _attachDevice
                  ? ref.watch(deviceInfoProvider)
                  : l10n.feedbackDeviceInfoHint,
            ),
            value: _attachDevice,
            onChanged: (on) => setState(() => _attachDevice = on),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('feedback-send'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: canSend ? _send : null,
          icon: Icon(
            feedbackRecipient.isEmpty ? Icons.copy : Icons.mail_outline,
          ),
          label: Text(
            feedbackRecipient.isEmpty
                ? l10n.feedbackCopy
                : l10n.feedbackSendMail,
          ),
        ),
      ],
    );
  }
}

String _categoryLabel(AppLocalizations l10n, FeedbackCategory category) =>
    switch (category) {
      FeedbackCategory.idea => l10n.feedbackIdea,
      FeedbackCategory.bug => l10n.feedbackBug,
      FeedbackCategory.praise => l10n.feedbackPraise,
      FeedbackCategory.other => l10n.feedbackOther,
    };
