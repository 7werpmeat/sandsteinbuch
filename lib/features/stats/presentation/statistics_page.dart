import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/ui/adaptive.dart';
import '../../../core/ui/stat_tile.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../log/domain/tour.dart';
import '../../log/presentation/tour_style_localization.dart';
import '../domain/stats_calculator.dart';

/// Four statistics tabs (P04). One year filter drives all tabs.
class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  /// `null` before the first data arrives; then a year or [_allTime].
  int? _year;
  bool _initialized = false;
  static const int _allTime = 0;

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(tourBookEntriesProvider);

    return AppPageScaffold(
      title: l10n.statisticsTitle,
      children: entries.when(
        loading: () => const [
          Center(child: CircularProgressIndicator.adaptive()),
        ],
        error: (error, stackTrace) => [
          Center(child: Text(l10n.tourBookLoadError)),
          TextButton(
            onPressed: () => ref.invalidate(tourBookEntriesProvider),
            child: Text(l10n.retryAction),
          ),
        ],
        data: (entries) {
          final calculator = StatsCalculator(entries);
          final years = calculator.years;
          if (!_initialized) {
            final now = DateTime.now().year;
            _year = years.contains(now)
                ? now
                : (years.isEmpty ? _allTime : years.first);
            _initialized = true;
          }
          final year = _year == _allTime ? null : _year;
          final stats = calculator.forYear(year);
          final tabs = <Widget Function(StatsSnapshot)>[
            _OverviewTab.new,
            _GradesTab.new,
            _AreasTab.new,
            _PartnersTab.new,
          ];

          return [
            _YearPicker(
              years: {...years, ?year}.toList()..sort((a, b) => b.compareTo(a)),
              value: _year ?? _allTime,
              onChanged: (value) => setState(() => _year = value),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: AppSegmented<int>(
                key: const Key('stats-tabs'),
                labels: {
                  0: l10n.statsOverview,
                  1: l10n.statsGrades,
                  2: l10n.statsAreas,
                  3: l10n.statsPartners,
                },
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            const SizedBox(height: 12),
            if (stats.tours == 0)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.statsEmpty, textAlign: TextAlign.center),
              )
            else
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: tabs[_tab](stats),
                ),
              ),
          ];
        },
      ),
    );
  }
}

class _YearPicker extends StatelessWidget {
  const _YearPicker({
    required this.years,
    required this.value,
    required this.onChanged,
  });

  final List<int> years;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            value == _StatisticsPageState._allTime
                ? l10n.statsAllTime
                : l10n.startSeason('$value'),
            style: theme.textTheme.titleLarge,
          ),
        ),
        DropdownButton<int>(
          key: const Key('stats-year-filter'),
          value: value,
          underline: const SizedBox.shrink(),
          items: [
            for (final year in years)
              DropdownMenuItem(value: year, child: Text('$year')),
            DropdownMenuItem(
              value: _StatisticsPageState._allTime,
              child: Text(l10n.statsAllYears),
            ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab(this.stats);

  final StatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = stats.partnerRanking.firstOrNull;
    return Column(
      key: const Key('stats-overview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatTileRow(
          tiles: [
            StatTile('${stats.tours}', l10n.startStatTours),
            StatTile('${stats.summits}', l10n.startStatSummits),
          ],
        ),
        const SizedBox(height: 8),
        StatTileRow(
          tiles: [
            StatTile(
              stats.hardestLead?.label ?? l10n.statsNone,
              l10n.statsHardestLead,
            ),
            StatTile(
              '${(stats.leadShare * 100).round()} %',
              l10n.statsLeadShare,
            ),
          ],
        ),
        _ChartCard(
          title: l10n.statsToursPerMonth,
          child: _MonthHistogram(counts: stats.toursPerMonth),
        ),
        if (top != null)
          _ChartCard(
            title: l10n.statsTopPartner,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    top.partner.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(l10n.statsToursCount(top.tours)),
              ],
            ),
          ),
      ],
    );
  }
}

class _GradesTab extends StatelessWidget {
  const _GradesTab(this.stats);

  final StatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxLead = _max(stats.leadPyramid.map((g) => g.count));
    final maxAll = _max(stats.gradeDistribution.map((g) => g.count));
    final perYear = stats.hardestLeadPerYear.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return Column(
      key: const Key('stats-grades'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatTileRow(
          tiles: [
            StatTile(
              stats.hardestLead?.label ?? l10n.statsNone,
              l10n.statsHardestLead,
            ),
            StatTile(
              stats.mostFrequentGrade?.label ?? l10n.statsNone,
              l10n.statsMostFrequentGrade,
            ),
          ],
        ),
        if (stats.leadPyramid.isNotEmpty)
          _ChartCard(
            title: l10n.statsGradePyramid,
            child: Column(
              children: [
                for (final g in stats.leadPyramid)
                  _BarRow(label: g.grade.label, value: g.count, max: maxLead),
              ],
            ),
          ),
        _ChartCard(
          title: l10n.statsGradeDistribution,
          child: Column(
            children: [
              for (final g in stats.gradeDistribution)
                _BarRow(
                  label: g.grade.label,
                  value: g.count,
                  max: maxAll,
                  secondary: true,
                ),
              if (stats.invalidGradeTours > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.statsInvalidGrades(stats.invalidGradeTours)),
                ),
            ],
          ),
        ),
        if (perYear.isNotEmpty)
          _ChartCard(
            title: l10n.statsHardestLeadPerYear,
            child: Column(
              children: [
                for (final MapEntry(:key, :value) in perYear)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text('$key')),
                        Text(
                          value.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AreasTab extends StatelessWidget {
  const _AreasTab(this.stats);

  final StatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = _max(stats.areas.map((a) => a.tours));
    return Column(
      key: const Key('stats-areas'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final area in stats.areas)
          _ChartCard(
            title: area.area,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.statsToursCount(area.tours)} · '
                  '${l10n.statsSummitsCount(area.summits)}',
                ),
                const SizedBox(height: 8),
                _Bar(fraction: area.tours / max),
              ],
            ),
          ),
      ],
    );
  }
}

class _PartnersTab extends StatelessWidget {
  const _PartnersTab(this.stats);

  final StatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxPartner = _max(stats.partnerRanking.map((p) => p.tours));
    final maxWeekday = _max(stats.weekdayCounts);
    final maxStyle = _max(stats.styleDistribution.values);
    // DateFormat.E gives the locale's short weekday; 2024-01-01 was a Monday.
    final weekday = DateFormat.E(Localizations.localeOf(context).toString());
    return Column(
      key: const Key('stats-partners'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChartCard(
          title: l10n.statsPartnerRanking,
          child: stats.partnerRanking.isEmpty
              ? Text(l10n.statsNoPartners)
              : Column(
                  children: [
                    for (final p in stats.partnerRanking)
                      _BarRow(
                        label: p.partner.name,
                        value: p.tours,
                        max: maxPartner,
                        labelWidth: 96,
                      ),
                  ],
                ),
        ),
        _ChartCard(
          title: l10n.statsWeekdays,
          child: Column(
            children: [
              for (var i = 0; i < 7; i++)
                _BarRow(
                  label: weekday.format(DateTime(2024, 1, 1 + i)),
                  value: stats.weekdayCounts[i],
                  max: maxWeekday,
                ),
            ],
          ),
        ),
        _ChartCard(
          title: l10n.statsStyles,
          child: Column(
            children: [
              for (final style in TourStyle.values)
                _BarRow(
                  label: tourStyleLabel(l10n, style),
                  value: stats.styleDistribution[style]!,
                  max: maxStyle,
                  labelWidth: 96,
                  secondary: true,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

int _max(Iterable<int> values) =>
    values.fold(1, (max, value) => value > max ? value : max);

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, this.secondary = false});

  final double fraction;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: fraction.clamp(0, 1),
        minHeight: 12,
        color: secondary ? scheme.secondary : scheme.primary,
        backgroundColor: scheme.outlineVariant,
      ),
    );
  }
}

/// Label, horizontal bar and count in one row.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    this.labelWidth = 56,
    this.secondary = false,
  });

  final String label;
  final int value;
  final int max;
  final double labelWidth;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(label, overflow: TextOverflow.ellipsis),
            ),
            Expanded(
              child: _Bar(fraction: value / max, secondary: secondary),
            ),
            SizedBox(
              width: 36,
              child: Text('$value', textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}

/// Twelve vertical bars, January to December.
class _MonthHistogram extends StatelessWidget {
  const _MonthHistogram({required this.counts});

  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = _max(counts);
    final month = DateFormat(
      'MMMMM',
      Localizations.localeOf(context).toString(),
    );
    final l10n = context.l10n;
    // No fixed height: labels grow with the text scale (P09-A2).
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 12; i++)
          Expanded(
            child: Semantics(
              label:
                  '${DateFormat.MMMM(Localizations.localeOf(context).toString()).format(DateTime(2024, i + 1))}: '
                  '${l10n.statsToursCount(counts[i])}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (counts[i] > 0)
                      Text('${counts[i]}', style: theme.textTheme.bodySmall),
                    Container(
                      height: 80 * counts[i] / max,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      month.format(DateTime(2024, i + 1)),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
