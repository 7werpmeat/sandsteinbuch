import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/ui/adaptive.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../log/domain/tour_book_entry.dart';
import '../../log/presentation/tour_style_localization.dart';
import '../domain/climbing_route.dart';
import 'route_badges.dart';
import '../../../core/ui/stat_tile.dart';

class RouteDetailPage extends ConsumerWidget {
  const RouteDetailPage({required this.routeId, super.key});

  /// Raw path segment; anything that is not a known id shows "not found".
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = int.tryParse(routeId);
    final route = id == null
        ? const AsyncValue<ClimbingRoute?>.data(null)
        : ref.watch(routeByIdProvider(id));

    return AppPageScaffold(
      title: l10n.routeDetailTitle,
      children: route.when(
        loading: () => const [
          Center(child: CircularProgressIndicator.adaptive()),
        ],
        error: (error, stackTrace) => [Center(child: Text(l10n.routeNotFound))],
        data: (route) => route == null
            ? [Center(child: Text(l10n.routeNotFound))]
            : _content(context, ref, route),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    ClimbingRoute route,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tours = ref.watch(routeToursProvider(route.id));
    final ownTours = tours.value ?? const <TourBookEntry>[];

    final watched = (ref.watch(watchlistProvider).value ?? const <int>{})
        .contains(route.id);

    return [
      Text(route.name, style: theme.textTheme.headlineSmall),
      Text('${route.summit} · ${route.area}', style: theme.textTheme.bodyLarge),
      if (route.isSample) ...[
        const SizedBox(height: 8),
        RouteBadges(route: route),
      ],
      const SizedBox(height: 12),
      _TopoPlaceholder(text: l10n.routeTopoPlaceholder),
      const SizedBox(height: 12),
      StatTileRow(
        tiles: [
          StatTile(route.grade, l10n.routeGradeLabel),
          StatTile('${ownTours.length}×', l10n.routeClimbedTile),
        ],
      ),
      const SizedBox(height: 12),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.routeDescriptionLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(route.description),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        l10n.routeAscents(ownTours.length),
        key: const Key('route-ascent-count'),
        style: theme.textTheme.titleMedium,
      ),
      if (ownTours.isNotEmpty) ...[
        const SizedBox(height: 8),
        AppSection(
          children: [
            for (final entry in ownTours)
              AppListTile(
                key: ValueKey('route-tour-${entry.tour.id}'),
                title: [
                  MaterialLocalizations.of(context)
                      .formatMediumDate(entry.tour.date),
                  if (entry.partners.isNotEmpty)
                    entry.partners.map((p) => p.name).join(', '),
                  tourStyleLabel(l10n, entry.tour.style),
                ].join(' · '),
                onTap: () =>
                    context.push(RoutePaths.editTourPath(entry.tour.id)),
              ),
          ],
        ),
      ],
      const SizedBox(height: 8),
      FilledButton.icon(
        key: const Key('route-log-tour'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: () => context.push(RoutePaths.createTourForRoute(route.id)),
        icon: const Icon(Icons.add),
        label: Text(l10n.routeLogTourAction),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        key: const Key('route-watchlist-toggle'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: () => ref
            .read(routeRepositoryProvider)
            .setWatched(route.id, watched: !watched),
        icon: Icon(watched ? Icons.star : Icons.star_border),
        label: Text(
          watched ? l10n.routeWatchlistRemove : l10n.routeWatchlistAdd,
        ),
      ),
    ];
  }
}

/// Dashed frame where real topos will appear once route data exists.
class _TopoPlaceholder extends StatelessWidget {
  const _TopoPlaceholder({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      key: const Key('route-topo-placeholder'),
      painter: _DashedBorderPainter(color: scheme.outline),
      child: SizedBox(
        height: 140,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.landscape_outlined, size: 40, color: scheme.outline),
              const SizedBox(height: 8),
              Text(text),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
