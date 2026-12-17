import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/router/route_paths.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../log/domain/tour_book_entry.dart';

/// Card used by all start page blocks; tappable cards get hover and focus.
class StartCard extends StatelessWidget {
  const StartCard({
    required this.child,
    this.onTap,
    this.padding = 16,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final body = Padding(padding: EdgeInsets.all(padding), child: child);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// Progress ring: [progress] 0..1, [center] drawn inside.
class GoalRing extends StatelessWidget {
  const GoalRing({
    required this.progress,
    required this.semanticsLabel,
    required this.center,
    this.size = 112,
    super.key,
  });

  final double progress;
  final String semanticsLabel;
  final Widget center;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress,
              scheme.primary,
              scheme.outlineVariant,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Center(child: FittedBox(child: center)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.color, this.track);

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 10.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, 2 * math.pi, false, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        arc,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// Calendar of [counts] (tours per day, oldest first, Monday-based weeks).
/// Screen readers get the totals, not the cells.
class ClimbingCalendar extends StatelessWidget {
  const ClimbingCalendar({required this.counts, super.key});

  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final weeks = counts.length ~/ 7;
    final days = counts.where((n) => n > 0).length;
    final tours = counts.fold(0, (a, b) => a + b);

    return Semantics(
      label: l10n.startCalendarSemantics(weeks, days, tours),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, c) {
            const gap = 3.0;
            final cell = math.min(
              20.0,
              (c.maxWidth - gap * (weeks - 1)) / weeks,
            );
            Color color(int n) => n == 0
                ? scheme.outlineVariant
                : n == 1
                ? scheme.primaryContainer
                : scheme.primary;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var w = 0; w < weeks; w++) ...[
                  if (w > 0) const SizedBox(width: gap),
                  Column(
                    children: [
                      for (var d = 0; d < 7; d++) ...[
                        if (d > 0) const SizedBox(height: gap),
                        Container(
                          width: cell,
                          height: cell,
                          decoration: BoxDecoration(
                            color: color(counts[w * 7 + d]),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Tour photo from the photo store, or a placeholder without photo.
class TourPhoto extends ConsumerWidget {
  const TourPhoto({required this.entry, this.height, super.key});

  final TourBookEntry entry;
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final file = ref
        .watch(photoStoreProvider)
        .value
        ?.resolve(entry.tour.photoPath);
    Widget placeholder() => ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.landscape_outlined, color: scheme.onSurfaceVariant),
      ),
    );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: file == null
          ? placeholder()
          : Image.file(
              file,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder(),
            ),
    );
  }
}

/// Horizontal strip of tours: swipe, mouse wheel and arrow keys.
class TourStrip extends StatefulWidget {
  const TourStrip({required this.entries, super.key});

  final List<TourBookEntry> entries;

  @override
  State<TourStrip> createState() => _TourStripState();
}

class _TourStripState extends State<TourStrip> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _by(double delta, {bool animate = true}) {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    final target = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
    if (animate) {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    } else {
      _controller.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = 84 + 100 * math.max(1.0, scale).toDouble();

    return Focus(
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is KeyUpEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          _by(212);
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _by(-212);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Listener(
        // Plain vertical wheel scrolls the strip while it can move.
        onPointerSignal: (event) {
          if (event is PointerScrollEvent &&
              event.scrollDelta.dx == 0 &&
              _controller.hasClients &&
              _controller.position.maxScrollExtent > 0) {
            GestureBinding.instance.pointerSignalResolver.register(
              event,
              (e) =>
                  _by((e as PointerScrollEvent).scrollDelta.dy, animate: false),
            );
          }
        },
        child: SizedBox(
          height: height,
          child: Scrollbar(
            controller: _controller,
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              itemCount: widget.entries.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final e = widget.entries[i];
                return SizedBox(
                  width: 200,
                  child: StartCard(
                    key: ValueKey('start-strip-${e.tour.id}'),
                    padding: 0,
                    onTap: () =>
                        context.push(RoutePaths.editTourPath(e.tour.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TourPhoto(entry: e, height: 84),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.route.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                MaterialLocalizations.of(context)
                                    .formatMediumDate(e.tour.date),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
