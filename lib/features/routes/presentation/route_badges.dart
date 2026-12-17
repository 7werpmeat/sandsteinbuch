import 'package:flutter/material.dart';

import '../../../core/l10n/context_l10n.dart';
import '../domain/climbing_route.dart';

/// Grade pill plus a "sample" pill for invented seed routes.
class RouteBadges extends StatelessWidget {
  const RouteBadges({required this.route, super.key});

  final ClimbingRoute route;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        GradePill(grade: route.grade),
        if (route.isSample)
          Chip(
            label: Text(
              context.l10n.routeSampleBadge,
              overflow: TextOverflow.ellipsis,
            ),
            backgroundColor: scheme.secondaryContainer,
          ),
      ],
    );
  }
}

/// Green grade pill used on route and tour cards.
class GradePill extends StatelessWidget {
  const GradePill({required this.grade, super.key});

  final String grade;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(grade, overflow: TextOverflow.ellipsis),
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      visualDensity: VisualDensity.compact,
    );
  }
}
