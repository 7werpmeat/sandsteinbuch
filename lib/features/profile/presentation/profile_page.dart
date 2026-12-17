import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/brand/app_icon_channel.dart';
import '../../../core/brand/gipfel_logo.dart';
import '../../../core/brand/logo_palette.dart';
import '../../../core/l10n/context_l10n.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../log/domain/partner.dart';
import '../domain/app_settings.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final partners = ref.watch(partnersProvider).value ?? const <Partner>[];
    final tourCounts = ref.watch(partnerTourCountsProvider);
    final settingsRepository = ref.read(settingsRepositoryProvider);
    final partnerRepository = ref.read(partnerRepositoryProvider);

    return AppPageScaffold(
      title: l10n.profileTitle,
      children: [
        _ProfileHeader(
          name: settings.displayName,
          onTap: () async {
            final name = await _showTextDialog(
              context,
              title: l10n.profileEditName,
              label: l10n.profileNameLabel,
              hint: l10n.profileNamePlaceholder,
              initial: settings.displayName,
              allowEmpty: true,
            );
            if (name != null) await settingsRepository.setDisplayName(name);
          },
        ),
        const SizedBox(height: 24),
        AppSection(
          header: l10n.profilePartnersTitle,
          children: [
            if (partners.isEmpty) AppListTile(title: l10n.profileNoPartners),
            for (final partner in partners)
              AppListTile(
                title:
                    '${partner.name} · '
                    '${l10n.statsToursCount(tourCounts[partner.id] ?? 0)}',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: ValueKey('partner-rename-${partner.id}'),
                      tooltip: l10n.profileRenameAction,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        final name = await _showTextDialog(
                          context,
                          title: l10n.profileRenameTitle,
                          label: l10n.tourPartnerNameLabel,
                          initial: partner.name,
                        );
                        if (name != null) {
                          await partnerRepository.renamePartner(
                            partner.id,
                            name,
                          );
                        }
                      },
                    ),
                    IconButton(
                      key: ValueKey('partner-delete-${partner.id}'),
                      tooltip: l10n.tourDeleteAction,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await _confirmDeletePartner(
                          context,
                          partner.name,
                          tourCounts[partner.id] ?? 0,
                        );
                        if (confirmed) {
                          await partnerRepository.deletePartner(partner.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            AppListTile(
              key: const Key('partner-add'),
              title: l10n.tourAddPartnerAction,
              onTap: () async {
                final name = await _showTextDialog(
                  context,
                  title: l10n.tourAddPartnerAction,
                  label: l10n.tourPartnerNameLabel,
                );
                if (name != null) await partnerRepository.createPartner(name);
              },
            ),
          ],
        ),
        AppSection(
          header: l10n.settingsTitle,
          children: [
            _SettingBlock(
              label: l10n.themeModeLabel,
              child: AppSegmented<ThemeMode>(
                labels: {
                  ThemeMode.system: l10n.themeSystem,
                  ThemeMode.light: l10n.themeLight,
                  ThemeMode.dark: l10n.themeDark,
                },
                selected: ref.watch(themeModeProvider),
                onChanged: ref.read(themeModeProvider.notifier).setMode,
              ),
            ),
            _SettingBlock(
              label: l10n.languageLabel,
              child: AppSegmented<String>(
                key: const Key('language-picker'),
                labels: {
                  'system': l10n.languageSystem,
                  'de': l10n.languageGerman,
                  'en': l10n.languageEnglish,
                },
                selected: settings.languageCode ?? 'system',
                onChanged: (code) => settingsRepository.setLanguage(
                  code == 'system' ? null : code,
                ),
              ),
            ),
            AppListTile(
              title: l10n.goalLabel,
              subtitle: settings.yearlyGoal == null
                  ? l10n.goalNone
                  : l10n.goalValue(settings.yearlyGoal!),
              onTap: () async {
                final result = await showAdaptiveDialog<({int? goal})>(
                  context: context,
                  builder: (_) => _GoalDialog(initial: settings.yearlyGoal),
                );
                if (result != null) {
                  await settingsRepository.setYearlyGoal(result.goal);
                }
              },
            ),
            AppListTile(
              key: const Key('profile-backup'),
              title: l10n.backupAction,
              onTap: () => context.push(RoutePaths.backup),
            ),
            AppListTile(
              title: l10n.feedbackAction,
              onTap: () => context.push(RoutePaths.feedback),
            ),
            AppListTile(
              key: const Key('profile-privacy'),
              title: l10n.privacyTitle,
              onTap: () => context.push(RoutePaths.privacy),
            ),
            AppListTile(
              key: const Key('profile-legal-notice'),
              title: l10n.legalNoticeTitle,
              onTap: () => context.push(RoutePaths.legalNotice),
            ),
            AppListTile(
              title: l10n.aboutTitle,
              onTap: () => context.push(RoutePaths.about),
            ),
          ],
        ),
        AppSection(
          header: l10n.appLogoTitle,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final palette in LogoPalette.values)
                    _LogoOption(
                      key: ValueKey('logo-${palette.name}'),
                      palette: palette,
                      name: _logoPaletteName(l10n, palette),
                      selected: palette == settings.logoPalette,
                      onTap: () async {
                        await settingsRepository.setLogoPalette(palette);
                        await setAppIcon(palette);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmed = name.trim();
    final initials = trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0])
        .join()
        .toUpperCase();

    return Semantics(
      button: true,
      label: l10n.profileEditName,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.primaryContainer,
                child: initials.isEmpty
                    ? Icon(Icons.person, color: scheme.primary, size: 32)
                    : Text(
                        initials,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trimmed.isEmpty ? l10n.profileNamePlaceholder : trimmed,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      l10n.profileLocalHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          child,
        ],
      ),
    );
  }
}

String _logoPaletteName(AppLocalizations l10n, LogoPalette palette) =>
    switch (palette) {
      LogoPalette.wald => l10n.logoPaletteWald,
      LogoPalette.elbe => l10n.logoPaletteElbe,
      LogoPalette.sand => l10n.logoPaletteSand,
      LogoPalette.abend => l10n.logoPaletteAbend,
      LogoPalette.moos => l10n.logoPaletteMoos,
      LogoPalette.nacht => l10n.logoPaletteNacht,
      LogoPalette.beere => l10n.logoPaletteBeere,
      LogoPalette.granit => l10n.logoPaletteGranit,
    };

class _LogoOption extends StatelessWidget {
  const _LogoOption({
    required this.palette,
    required this.name,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final LogoPalette palette;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 72, minHeight: 48),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? theme.colorScheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GipfelLogo(palette: palette),
              const SizedBox(height: 4),
              Text(
                name,
                style: theme.textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Returns the trimmed text, or null when cancelled or (unless [allowEmpty]) blank.
Future<String?> _showTextDialog(
  BuildContext context, {
  required String title,
  required String label,
  String? hint,
  String initial = '',
  bool allowEmpty = false,
}) {
  return showAdaptiveDialog<String>(
    context: context,
    builder: (_) => _TextDialog(
      title: title,
      label: label,
      hint: hint,
      initial: initial,
      allowEmpty: allowEmpty,
    ),
  );
}

Future<bool> _confirmDeletePartner(
  BuildContext context,
  String name,
  int tourCount,
) async {
  final confirmed = await showAdaptiveDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog.adaptive(
        title: Text(l10n.profileDeletePartnerTitle),
        content: Text(
          tourCount > 0
              ? l10n.profileDeletePartnerLinked(name, tourCount)
              : l10n.profileDeletePartnerUnlinked(name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.tourCancelAction),
          ),
          TextButton(
            key: const Key('partner-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.tourDeleteAction),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.initial,
    required this.allowEmpty,
    this.hint,
  });

  final String title;
  final String label;
  final String? hint;
  final String initial;
  final bool allowEmpty;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty && !widget.allowEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog.adaptive(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.tourCancelAction),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.saveAction)),
      ],
    );
  }
}

/// Pops `(goal: null)` to remove the goal, `null` when cancelled.
class _GoalDialog extends StatefulWidget {
  const _GoalDialog({required this.initial});

  final int? initial;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final goal = int.tryParse(_controller.text.trim());
    if (goal == null || goal < 1 || goal > 999) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop((goal: goal));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog.adaptive(
      title: Text(l10n.goalLabel),
      content: TextField(
        key: const Key('goal-field'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        onChanged: (_) {
          if (_invalid) setState(() => _invalid = false);
        },
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: l10n.goalDialogLabel,
          errorText: _invalid ? l10n.goalInvalid : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop((goal: null)),
          child: Text(l10n.removeAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.tourCancelAction),
        ),
        TextButton(onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}
