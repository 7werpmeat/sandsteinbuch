import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../domain/tour.dart';
import '../domain/tour_book_entry.dart';
import 'tour_badges.dart';
import 'tour_style_localization.dart';

class TourBookPage extends ConsumerStatefulWidget {
  const TourBookPage({super.key});

  @override
  ConsumerState<TourBookPage> createState() => _TourBookPageState();
}

class _TourBookPageState extends ConsumerState<TourBookPage> {
  int? _selectedYear;
  TourStyle? _selectedStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(tourBookEntriesProvider);

    return AppPageScaffold(
      title: l10n.tourBookTitle,
      actions: [
        IconButton(
          key: const Key('tour-add'),
          tooltip: l10n.tourCreateAction,
          icon: const Icon(Icons.add),
          onPressed: () => context.push(RoutePaths.createTour),
        ),
      ],
      children: entries.when(
        loading: () => [
          const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
        ],
        error: (error, stackTrace) => [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.tourBookLoadError),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(tourBookEntriesProvider),
                  child: Text(l10n.retryAction),
                ),
              ],
            ),
          ),
        ],
        data: _buildTourList,
      ),
    );
  }

  List<Widget> _buildTourList(List<TourBookEntry> entries) {
    final l10n = context.l10n;
    final years = <int>{for (final entry in entries) entry.tour.date.year};
    if (_selectedYear != null) years.add(_selectedYear!);
    final sortedYears = years.toList()..sort((a, b) => b.compareTo(a));
    final filteredEntries = entries.where((entry) {
      return (_selectedYear == null || entry.tour.date.year == _selectedYear) &&
          (_selectedStyle == null || entry.tour.style == _selectedStyle);
    }).toList();

    if (entries.isEmpty) {
      return [
        const SizedBox(height: 24),
        Center(child: Text(l10n.tourBookEmpty)),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: () => context.push(RoutePaths.createTour),
            icon: const Icon(Icons.add),
            label: Text(l10n.tourCreateAction),
          ),
        ),
      ];
    }

    return [
      Text(
        _selectedYear == null
            ? l10n.tourBookCount(filteredEntries.length)
            : l10n.tourBookCountInYear(
                filteredEntries.length,
                '$_selectedYear',
              ),
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      _buildFilters(l10n, sortedYears),
      const SizedBox(height: 16),
      if (filteredEntries.isEmpty)
        _buildNoResults(l10n)
      else
        for (final entry in filteredEntries) ...[
          _buildTourCard(entry),
          const SizedBox(height: 12),
        ],
    ];
  }

  Widget _buildFilters(AppLocalizations l10n, List<int> years) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final year in years)
            _gap(
              ChoiceChip(
                key: ValueKey('tour-year-$year'),
                label: Text('$year'),
                selected: _selectedYear == year,
                // Tapping the selected chip again clears the year filter.
                onSelected: (selected) =>
                    setState(() => _selectedYear = selected ? year : null),
              ),
            ),
          _gap(
            SizedBox(
              height: 24,
              child: VerticalDivider(width: 1, color: scheme.outlineVariant),
            ),
          ),
          for (final style in TourStyle.values)
            _gap(
              ChoiceChip(
                key: ValueKey('tour-style-${style.name}'),
                label: Text(tourStyleLabel(l10n, style)),
                selected: _selectedStyle == style,
                onSelected: (selected) =>
                    setState(() => _selectedStyle = selected ? style : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(right: 8), child: child);
  }

  Widget _buildNoResults(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(l10n.tourBookNoFilterResults),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('tour-clear-filters'),
            onPressed: () {
              setState(() {
                _selectedYear = null;
                _selectedStyle = null;
              });
            },
            child: Text(l10n.tourBookClearFiltersAction),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(int tourId) async {
    final l10n = context.l10n;
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(l10n.tourDeleteTitle),
        content: Text(l10n.tourDeleteConfirmation),
        actions: [
          TextButton(
            key: const Key('tour-delete-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.tourCancelAction),
          ),
          FilledButton(
            key: const Key('tour-delete-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.tourDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(tourRepositoryProvider).delete(tourId);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.tourDeleteError)));
    }
  }

  Widget _buildTourCard(TourBookEntry entry) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final partners = entry.partners.isEmpty
        ? l10n.tourBookNoPartners
        : entry.partners.map((partner) => partner.name).join(', ');

    return Card(
      key: ValueKey('tour-book-card-${entry.tour.id}'),
      child: InkWell(
        key: ValueKey('tour-edit-${entry.tour.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(RoutePaths.editTourPath(entry.tour.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.route.name} · ${entry.route.summit}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              // Mockup: date and partners share one line under the title.
              Text(
                '${MaterialLocalizations.of(context).formatMediumDate(entry.tour.date)}'
                ' · $partners',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (entry.tour.notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  entry.tour.notes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TourBadges(entry: entry),
                        Chip(
                          label: Text(
                            entry.route.area,
                            overflow: TextOverflow.ellipsis,
                          ),
                          side: BorderSide(color: scheme.outline),
                          backgroundColor: Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: ValueKey('tour-delete-${entry.tour.id}'),
                    tooltip: l10n.tourDeleteAction,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(entry.tour.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
