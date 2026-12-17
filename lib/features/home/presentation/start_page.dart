import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/brand/gipfel_logo.dart';
import '../../../core/brand/logo_palette.dart';
import '../../../core/l10n/context_l10n.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../log/domain/tour.dart';
import '../../log/domain/tour_book_entry.dart';
import '../domain/start_summary.dart';
import 'start_widgets.dart';

class StartPage extends ConsumerWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entries = ref.watch(tourBookEntriesProvider);
    final settings = ref.watch(settingsProvider).value;
    final name = settings?.displayName ?? '';

    return AppPageScaffold(
      title: name.isEmpty ? l10n.startHelloAnonymous : l10n.startHello(name),
      children: [
        entries.when(
          loading: () =>
              const Center(child: CircularProgressIndicator.adaptive()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.startLoadError),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(tourBookEntriesProvider),
                  child: Text(l10n.retryAction),
                ),
              ],
            ),
          ),
          data: (list) {
            final now = DateTime.now();
            return _StartContent(
              summary: StartSummary.fromEntries(list, now.year),
              today: now,
              name: name,
              goal: settings?.yearlyGoal,
              palette: settings?.logoPalette ?? LogoPalette.wald,
            );
          },
        ),
      ],
    );
  }
}

class _StartContent extends ConsumerWidget {
  const _StartContent({
    required this.summary,
    required this.today,
    required this.name,
    required this.goal,
    required this.palette,
  });

  final StartSummary summary;
  final DateTime today;
  final String name;
  final int? goal;
  final LogoPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final latest = summary.latest;
    final header = Row(
      children: [
        GipfelLogo(size: 32, palette: palette),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n.startWelcome,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );

    // H11: no tour yet, a checklist replaces all cards.
    if (latest == null) {
      return _Constrained(
        children: [
          header,
          _Checklist(hasName: name.isNotEmpty, hasGoal: goal != null),
        ],
      );
    }

    final days = summary.climbingDays(today);
    final anniversaries = summary.anniversaries(today);
    final recent =
        (List.of(summary.entries)..sort((a, b) {
              final c = b.tour.date.compareTo(a.tour.date);
              return c != 0 ? c : b.tour.id.compareTo(a.tour.id);
            }))
            .take(3)
            .toList();
    final lead = summary.hardestLead;
    final cards = <Widget>[
      if (days.any((n) => n > 0)) _CalendarCard(days),
      if (anniversaries.isNotEmpty)
        _AnniversaryCard(entries: anniversaries, today: today),
      if (lead != null) _HardestLeadCard(summary: summary, label: lead.label),
      if (summary.newSummits.isNotEmpty) _NewSummitsCard(summary),
      if (summary.areas.isNotEmpty) _AreasCard(summary),
      if (summary.milestone.total > 0) _MilestoneCard(summary.milestone),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Same breakpoint as NavigationShellScaffold.
        final wide = constraints.maxWidth >= 700;
        final left = <Widget>[];
        final right = <Widget>[];
        for (var i = 0; i < cards.length; i++) {
          (wide && i.isOdd ? right : left).add(cards[i]);
        }
        Widget column(List<Widget> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              items[i],
            ],
          ],
        );
        return _Constrained(
          children: [
            header,
            _SeasonCard(summary: summary, goal: goal),
            _ActionRow(latest: latest),
            _Section(
              title: l10n.startLatestTours,
              child: TourStrip(entries: recent),
            ),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: column(left)),
                  if (right.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(child: column(right)),
                  ],
                ],
              )
            else
              column(left),
          ],
        );
      },
    );
  }
}

class _Constrained extends StatelessWidget {
  const _Constrained({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// H1: ring (summits against yearly goal) plus tours, lead share.
class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.summary, required this.goal});

  final StartSummary summary;
  final int? goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goal = this.goal;

    Widget stat(String value, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );

    final stats = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        stat('${summary.tours}', l10n.startStatTours),
        stat('${(summary.leadShare * 100).round()} %', l10n.startStatLead),
        if (goal == null) stat('${summary.summits}', l10n.startStatSummits),
      ],
    );

    return StartCard(
      key: const Key('start-goal-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.startSeason('${summary.year}'),
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          if (goal == null) ...[
            stats,
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(l10n.startGoalNotSet)),
                TextButton(
                  onPressed: () => context.go(RoutePaths.profile),
                  child: Text(l10n.startGoalSetAction),
                ),
              ],
            ),
          ] else
            Row(
              children: [
                GoalRing(
                  progress: summary.goalProgress(goal),
                  semanticsLabel: l10n.startRingSemantics(
                    summary.summits,
                    goal,
                  ),
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${summary.summits}/$goal',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        l10n.startStatSummits,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: stats),
              ],
            ),
        ],
      ),
    );
  }
}

/// Mockup D9: log the same route, style and partners again for today.
Future<void> _repeat(
  BuildContext context,
  WidgetRef ref,
  TourBookEntry entry,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = context.l10n.startRepeatDone;
  final error = context.l10n.tourSaveError;
  try {
    await ref
        .read(tourRepositoryProvider)
        .create(
          Tour(
            id: 0,
            routeId: entry.tour.routeId,
            date: DateTime.now(),
            style: entry.tour.style,
            notes: '',
          ),
          partnerIds: [for (final p in entry.partners) p.id],
        );
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } on Exception {
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }
}

/// H2: create, repeat latest tour, watchlist.
class _ActionRow extends ConsumerWidget {
  const _ActionRow({required this.latest});

  final TourBookEntry latest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final watchlist = ref.watch(watchlistProvider).value?.length ?? 0;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => context.push(RoutePaths.createTour),
          icon: const Icon(Icons.add),
          label: Text(l10n.tourCreateAction),
        ),
        OutlinedButton.icon(
          key: const Key('start-repeat-tour'),
          onPressed: () => _repeat(context, ref, latest),
          icon: const Icon(Icons.replay),
          label: Text(l10n.startRepeatAction),
        ),
        OutlinedButton.icon(
          key: const Key('start-watchlist'),
          onPressed: () => context.go('${RoutePaths.search}?watchlist=1'),
          icon: const Icon(Icons.bookmark_border),
          label: Text(l10n.startActionWatchlist(watchlist)),
        ),
      ],
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard(this.days);

  final List<int> days;

  @override
  Widget build(BuildContext context) {
    return StartCard(
      child: _Section(
        title: context.l10n.startCalendarTitle,
        child: ClimbingCalendar(counts: days),
      ),
    );
  }
}

/// H5: shown without photo too (open question default).
class _AnniversaryCard extends ConsumerWidget {
  const _AnniversaryCard({required this.entries, required this.today});

  final List<TourBookEntry> entries;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final first = entries.first;
    final withPhoto = entries.firstWhere(
      (e) => e.tour.photoPath != null,
      orElse: () => first,
    );
    return StartCard(
      key: const Key('start-anniversary'),
      padding: 0,
      onTap: () => context.push(RoutePaths.editTourPath(first.tour.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (withPhoto.tour.photoPath != null)
            TourPhoto(entry: withPhoto, height: 120),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.startAnniversaryTitle(today.year - first.tour.date.year),
                  style: theme.textTheme.labelLarge,
                ),
                for (final e in entries.take(3))
                  Text(
                    '${e.route.name} · ${e.route.summit}',
                    style: theme.textTheme.titleMedium,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HardestLeadCard extends StatelessWidget {
  const _HardestLeadCard({required this.summary, required this.label});

  final StartSummary summary;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StartCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.startHardestLeadTitle('${summary.year}'),
              style: theme.textTheme.labelLarge,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NewSummitsCard extends StatelessWidget {
  const _NewSummitsCard(this.summary);

  final StartSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final names = summary.newSummits;

    return StartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.startNewSummits('${summary.year}'),
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Text(
                '+${names.length}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(names.join(', ')),
        ],
      ),
    );
  }
}

class _AreasCard extends StatelessWidget {
  const _AreasCard(this.summary);

  final StartSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return StartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.startAreasTitle('${summary.year}'),
            style: theme.textTheme.labelLarge,
          ),
          for (final a in summary.areas.take(3)) ...[
            const SizedBox(height: 6),
            Text(a.area, style: theme.textTheme.titleMedium),
            Text(
              l10n.startAreaLine(a.tours, a.summits),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard(this.milestone);

  final SummitMilestone milestone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reached = milestone.reached;
    final base = reached ?? 0;
    final value = (milestone.total - base) / (milestone.next - base);
    return StartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.startMilestoneTitle, style: theme.textTheme.labelLarge),
          if (reached != null)
            Text(
              l10n.startMilestoneReached(reached),
              style: theme.textTheme.titleMedium,
            ),
          const SizedBox(height: 4),
          Text(
            l10n.startMilestoneNext(
              milestone.next - milestone.total,
              milestone.next,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: theme.colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// H11: first-start checklist, gone once a tour exists.
class _Checklist extends StatelessWidget {
  const _Checklist({required this.hasName, required this.hasGoal});

  final bool hasName;
  final bool hasGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    Widget item(String label, bool done, VoidCallback onTap) => Semantics(
      checked: done,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: done
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return StartCard(
      key: const Key('start-checklist'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.startChecklistTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          item(
            l10n.startChecklistName,
            hasName,
            () => context.go(RoutePaths.profile),
          ),
          item(
            l10n.startChecklistGoal,
            hasGoal,
            () => context.go(RoutePaths.profile),
          ),
          item(
            l10n.startChecklistTour,
            false,
            () => context.push(RoutePaths.createTour),
          ),
        ],
      ),
    );
  }
}
