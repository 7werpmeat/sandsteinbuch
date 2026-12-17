import 'package:flutter/material.dart';

import '../../../core/l10n/context_l10n.dart';
import '../domain/tour_book_entry.dart';
import 'tour_style_localization.dart';

/// Grade (green tint) and style (brown tint) pills, as in the app mockup.
class TourBadges extends StatelessWidget {
  const TourBadges({required this.entry, super.key});

  final TourBookEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        Chip(
          label: Text(entry.route.grade, overflow: TextOverflow.ellipsis),
          backgroundColor: scheme.primaryContainer,
        ),
        Chip(
          label: Text(
            tourStyleLabel(context.l10n, entry.tour.style),
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: scheme.secondaryContainer,
        ),
      ],
    );
  }
}
