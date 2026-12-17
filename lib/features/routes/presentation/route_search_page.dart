import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../domain/climbing_route.dart';
import '../domain/route_search_query.dart';
import '../domain/saxon_grade.dart';
import 'route_badges.dart';

class RouteSearchPage extends ConsumerStatefulWidget {
  const RouteSearchPage({this.onlyWatchlist = false, super.key});

  /// Start page link "Merkliste": opens with the watchlist filter on.
  final bool onlyWatchlist;

  @override
  ConsumerState<RouteSearchPage> createState() => _RouteSearchPageState();
}

class _RouteSearchPageState extends ConsumerState<RouteSearchPage> {
  RouteSearchQuery _query = const RouteSearchQuery();
  bool _onlyNotClimbed = false;
  late bool _onlyWatchlist = widget.onlyWatchlist;
  Timer? _debounce;

  @override
  void didUpdateWidget(RouteSearchPage old) {
    super.didUpdateWidget(old);
    if (widget.onlyWatchlist && !old.onlyWatchlist) _onlyWatchlist = true;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = _query.copyWith(text: text));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = ref.watch(routeSearchResultsProvider(_query));
    final ascents = ref.watch(routeAscentCountsProvider);
    final watchlist = ref.watch(watchlistProvider).value ?? const <int>{};

    return AppPageScaffold(
      title: l10n.routeSearchTitle,
      children: [
        if (isApplePlatform)
          CupertinoSearchTextField(
            key: const Key('route-search-field'),
            placeholder: l10n.routeSearchHint,
            // Material glyphs: the Cupertino icon font is not bundled.
            prefixIcon: const Icon(Icons.search),
            suffixIcon: const Icon(Icons.cancel),
            onChanged: _onTextChanged,
          )
        else
          TextField(
            key: const Key('route-search-field'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.routeSearchHint,
            ),
            onChanged: _onTextChanged,
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _MenuChip(
              key: const Key('route-area-filter'),
              label: _query.area ?? l10n.routeAllAreas,
              selected: _query.area != null,
              onPressed: _pickArea,
            ),
            _MenuChip(
              key: const Key('route-grade-filter'),
              label: _gradeLabel(),
              selected: _query.minGrade != null || _query.maxGrade != null,
              onPressed: _pickGrades,
            ),
            _MenuChip(
              key: const Key('route-sort-chip'),
              label: l10n.routeSortChip(
                _query.sort == RouteSort.name
                    ? l10n.routeSortName
                    : l10n.routeSortGrade,
              ),
              selected: false,
              icon: Icons.swap_vert,
              onPressed: () => setState(
                () => _query = _query.copyWith(
                  sort: _query.sort == RouteSort.name
                      ? RouteSort.grade
                      : RouteSort.name,
                ),
              ),
            ),
            FilterChip(
              key: const Key('route-not-climbed'),
              label: Text(l10n.routeNotClimbedFilter),
              selected: _onlyNotClimbed,
              onSelected: (on) => setState(() => _onlyNotClimbed = on),
            ),
            FilterChip(
              key: const Key('route-watchlist-filter'),
              label: Text(l10n.routeWatchlistFilter),
              selected: _onlyWatchlist,
              onSelected: (on) => setState(() => _onlyWatchlist = on),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...results.when(
          loading: () => const [
            Center(child: CircularProgressIndicator.adaptive()),
          ],
          error: (error, stackTrace) => [
            Center(child: Text(l10n.tourRoutesLoadError)),
            TextButton(
              onPressed: () =>
                  ref.invalidate(routeSearchResultsProvider(_query)),
              child: Text(l10n.retryAction),
            ),
          ],
          data: (all) {
            final routes = [
              for (final route in all)
                if ((!_onlyNotClimbed || (ascents[route.id] ?? 0) == 0) &&
                    (!_onlyWatchlist || watchlist.contains(route.id)))
                  route,
            ];
            if (routes.isEmpty) {
              return [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text(l10n.routeSearchNoResults)),
                ),
              ];
            }
            return [
              for (final route in routes)
                _RouteCard(
                  route: route,
                  ascents: ascents[route.id] ?? 0,
                  watched: watchlist.contains(route.id),
                ),
              if (routes.any((route) => route.isSample))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.routeSampleFooter,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ];
          },
        ),
      ],
    );
  }

  String _gradeLabel() {
    final l10n = context.l10n;
    if (_query.minGrade == null && _query.maxGrade == null) {
      return l10n.routeGradeAll;
    }
    return l10n.routeGradeRange(
      (_query.minGrade ?? SaxonGrade.all.first).label,
      (_query.maxGrade ?? SaxonGrade.all.last).label,
    );
  }

  Future<void> _pickArea() async {
    final l10n = context.l10n;
    final areas = await ref.read(routeAreasProvider.future);
    if (!mounted) return;
    final picked = await showModalBottomSheet<({String? area})>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final area in <String?>[null, ...areas])
              ListTile(
                title: Text(area ?? l10n.routeAllAreas),
                trailing: area == _query.area ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(sheetContext).pop((area: area)),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _query = _query.copyWith(area: () => picked.area));
    }
  }

  Future<void> _pickGrades() async {
    final last = (SaxonGrade.all.length - 1).toDouble();
    var range = RangeValues(
      (_query.minGrade?.rank ?? 0).toDouble(),
      (_query.maxGrade?.rank ?? SaxonGrade.all.length - 1).toDouble(),
    );
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final l10n = sheetContext.l10n;
          void apply(RangeValues values) {
            setSheetState(() => range = values);
            final min = values.start.round();
            final max = values.end.round();
            setState(
              () => _query = _query.copyWith(
                minGrade: () => min == 0 ? null : SaxonGrade.all[min],
                maxGrade: () =>
                    max == last.round() ? null : SaxonGrade.all[max],
              ),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.routeGradeSheetTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${SaxonGrade.all[range.start.round()].label}'
                    ' – ${SaxonGrade.all[range.end.round()].label}',
                    style: Theme.of(sheetContext).textTheme.headlineSmall,
                  ),
                  RangeSlider(
                    key: const Key('route-grade-slider'),
                    values: range,
                    max: last,
                    divisions: last.round(),
                    labels: RangeLabels(
                      SaxonGrade.all[range.start.round()].label,
                      SaxonGrade.all[range.end.round()].label,
                    ),
                    onChanged: apply,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(l10n.doneAction),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Chip that opens a picker; shows a dropdown arrow like the mockup.
class _MenuChip extends StatelessWidget {
  const _MenuChip({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon = Icons.arrow_drop_down,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ActionChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          Icon(icon, size: 18),
        ],
      ),
      backgroundColor: selected ? scheme.primaryContainer : null,
      side: selected ? BorderSide(color: scheme.primary) : null,
      onPressed: onPressed,
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.ascents,
    required this.watched,
  });

  final ClimbingRoute route;
  final int ascents;
  final bool watched;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: ValueKey('route-card-${route.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RoutePaths.routeDetailsPath(route.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(route.name, style: theme.textTheme.titleMedium),
                    Text(
                      '${route.summit} · ${route.area}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (ascents > 0 || watched || route.isSample)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            if (ascents > 0)
                              _Marker(
                                icon: Icons.check_circle,
                                color: scheme.primary,
                                text: l10n.routeClimbedCount(ascents),
                              ),
                            if (watched)
                              _Marker(
                                icon: Icons.star,
                                color: scheme.secondary,
                                text: l10n.routeWatchlistFilter,
                              ),
                            if (route.isSample)
                              _Marker(
                                icon: Icons.science_outlined,
                                color: scheme.onSurfaceVariant,
                                text: l10n.routeSampleBadge,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GradePill(grade: route.grade),
            ],
          ),
        ),
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
