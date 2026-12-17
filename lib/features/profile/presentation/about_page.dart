import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/brand/gipfel_logo.dart';
import '../../../core/brand/logo_palette.dart';
import '../../../core/l10n/context_l10n.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../backup/presentation/backup_file_service.dart';
import '../../routes/domain/route_importer.dart';

const sourceCodeUrl = 'https://github.com/7werpmeat/sandsteinbuch';

/// Opens an external web link; returns false when no browser could be opened.
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

final urlLauncherProvider = Provider<ExternalUrlLauncher>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  Future<void> _importRoutes(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ({String text, String extension})? file;
    try {
      file = await ref.read(backupFileServiceProvider).pickText(const [
        'json',
        'csv',
      ]);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
      return;
    }
    if (file == null) return;
    try {
      final r = await ref.read(routeFileImportProvider)(
        file.text,
        csv: file.extension == 'csv',
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.routeImportDone(r.inserted, r.updated, r.deleted, r.unchanged),
          ),
        ),
      );
    } on RouteImportException catch (error) {
      final first = error.issues.first;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.routeImportFailed(
              error.issues.length,
              first.line,
              first.message,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sources = ref.watch(routeSourcesProvider).value ?? const [];
    final palette =
        ref.watch(settingsProvider).value?.logoPalette ?? LogoPalette.wald;

    return AppPageScaffold(
      title: l10n.aboutTitle,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              GipfelLogo(size: 64, palette: palette),
              Text(
                l10n.aboutVersion(
                  const String.fromEnvironment(
                    'FLUTTER_BUILD_NAME',
                    defaultValue: 'dev',
                  ),
                ),
                style: theme.textTheme.bodyMedium,
              ),
              Text(l10n.aboutOffline, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppSection(
          header: l10n.aboutSourcesTitle,
          children: [
            if (sources.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.aboutNoSources),
              )
            else
              for (final source in sources)
                AppListTile(
                  key: ValueKey('route-source-${source.name}'),
                  title: source.name,
                  subtitle: l10n.aboutSource(
                    source.name,
                    source.dataVersion,
                    source.license,
                  ),
                ),
          ],
        ),
        AppSection(
          children: [
            AppListTile(
              title: l10n.aboutLicenses,
              onTap: () => showLicensePage(context: context),
            ),
            AppListTile(
              key: const Key('open-repo'),
              title: l10n.aboutSourceCode,
              onTap: () =>
                  ref.read(urlLauncherProvider)(Uri.parse(sourceCodeUrl)),
            ),
            // P08: route import exists only in debug builds.
            if (kDebugMode)
              AppListTile(
                key: const Key('debug-import-routes'),
                title: l10n.debugImportRoutes,
                onTap: () => _importRoutes(context, ref),
              ),
          ],
        ),
      ],
    );
  }
}
