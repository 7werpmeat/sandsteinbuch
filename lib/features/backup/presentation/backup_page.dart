import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../domain/backup_data.dart';
import '../domain/backup_repository.dart';
import 'backup_file_service.dart';

/// P07: export as JSON/CSV and import a JSON backup with preview.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;

  String get _stamp {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final failed = context.l10n.backupFailed;
    setState(() => _busy = true);
    try {
      await action();
    } on Exception {
      _snack(failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<(String, String, String)> _json() async {
    final data = await ref.read(backupRepositoryProvider).exportData();
    return (
      'gipfelbuch-backup-$_stamp.json',
      encodeBackupJson(data),
      'application/json',
    );
  }

  Future<(String, String, String)> _csv() async {
    final entries = await ref.read(tourBookEntriesProvider.future);
    return (
      'gipfelbuch-touren-$_stamp.csv',
      encodeToursCsv(entries),
      'text/csv',
    );
  }

  Future<void> _save(Future<(String, String, String)> Function() build) =>
      _run(() async {
        final savedText = context.l10n.backupSaved;
        final (name, text, mime) = await build();
        final saved = await ref
            .read(backupFileServiceProvider)
            .save(name, text, mime);
        if (saved) _snack(savedText);
      });

  Future<void> _share(Future<(String, String, String)> Function() build) =>
      _run(() async {
        final (name, text, mime) = await build();
        await ref.read(backupFileServiceProvider).share(name, text, mime);
      });

  Future<void> _import() async {
    final l10n = context.l10n;
    final repository = ref.read(backupRepositoryProvider);
    final String? text;
    try {
      text = await ref.read(backupFileServiceProvider).pickJson();
    } on Exception {
      _snack(l10n.backupFailed);
      return;
    }
    if (text == null || !mounted) return;

    final BackupData data;
    try {
      data = decodeBackupJson(text);
    } on BackupFormatException catch (error) {
      _snack(l10n.backupError(_reason(l10n, error.code)));
      return;
    }

    ImportPreview? preview;
    await _run(() async => preview = await repository.previewImport(data));
    final p = preview;
    if (p == null || !mounted) return;
    if (p.isEmpty) {
      _snack(l10n.backupNothingNew);
      return;
    }
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(l10n.backupPreviewTitle),
        content: Text(
          l10n.backupPreviewBody(
            p.newRoutes,
            p.newPartners,
            p.newTours,
            p.duplicateTours,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.tourCancelAction),
          ),
          FilledButton(
            key: const Key('backup-import-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.backupImportAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      final result = await repository.importData(data);
      _snack(l10n.backupImported(result.newTours));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppPageScaffold(
      title: l10n.backupTitle,
      children: [
        Text(l10n.backupIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        if (_busy) const LinearProgressIndicator(),
        _ExportCard(
          icon: Icons.backup_outlined,
          title: l10n.backupExportJson,
          hint: l10n.backupExportJsonHint,
          keyPrefix: 'backup-json',
          onSave: _busy ? null : () => _save(_json),
          onShare: _busy ? null : () => _share(_json),
        ),
        const SizedBox(height: 12),
        _ExportCard(
          icon: Icons.table_chart_outlined,
          title: l10n.backupExportCsv,
          hint: l10n.backupExportCsvHint,
          keyPrefix: 'backup-csv',
          onSave: _busy ? null : () => _save(_csv),
          onShare: _busy ? null : () => _share(_csv),
        ),
        const SizedBox(height: 24),
        FilledButton.tonalIcon(
          key: const Key('backup-import'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _busy ? null : _import,
          icon: const Icon(Icons.file_open_outlined),
          label: Text(l10n.backupImport),
        ),
        const SizedBox(height: 8),
        Text(l10n.backupImportHint, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

String _reason(AppLocalizations l10n, BackupError code) => switch (code) {
  BackupError.notJson => l10n.backupErrorNotJson,
  BackupError.wrongFormat => l10n.backupErrorWrongFormat,
  BackupError.unsupportedVersion => l10n.backupErrorVersion,
  BackupError.invalidField => l10n.backupErrorField,
  BackupError.brokenReference => l10n.backupErrorReference,
};

class _ExportCard extends StatelessWidget {
  const _ExportCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.keyPrefix,
    required this.onSave,
    required this.onShare,
  });

  final IconData icon;
  final String title;
  final String hint;
  final String keyPrefix;
  final VoidCallback? onSave;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(hint, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: Key('$keyPrefix-save'),
                  onPressed: onSave,
                  icon: const Icon(Icons.save_alt),
                  label: Text(l10n.backupSave),
                ),
                OutlinedButton.icon(
                  key: Key('$keyPrefix-share'),
                  onPressed: onShare,
                  icon: Icon(Icons.adaptive.share),
                  label: Text(l10n.backupShare),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
