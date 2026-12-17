import '../../log/domain/tour_book_entry.dart';
import '../../routes/domain/saxon_grade.dart';
import '../../stats/domain/stats_calculator.dart';

/// Key figures for the start page, computed from the local tour log.
class StartSummary {
  const StartSummary({
    required this.entries,
    required this.year,
    required this.tours,
    required this.summits,
    required this.latest,
    required this.newSummits,
    required this.leadShare,
    required this.hardestLead,
    required this.areas,
    required this.milestone,
  });

  factory StartSummary.fromEntries(List<TourBookEntry> entries, int year) {
    final ofYear = [
      for (final e in entries)
        if (e.tour.date.year == year) e,
    ];
    final firstYearBySummit = <String, int>{};
    for (final e in entries) {
      final y = e.tour.date.year;
      firstYearBySummit.update(
        e.route.summit,
        (first) => y < first ? y : first,
        ifAbsent: () => y,
      );
    }

    TourBookEntry? latest;
    for (final e in entries) {
      final newer =
          latest == null ||
          e.tour.date.isAfter(latest.tour.date) ||
          (e.tour.date == latest.tour.date && e.tour.id > latest.tour.id);
      if (newer) latest = e;
    }

    final stats = StatsCalculator(entries).forYear(year);
    return StartSummary(
      entries: entries,
      year: year,
      tours: ofYear.length,
      summits: {for (final e in ofYear) e.route.summit}.length,
      latest: latest,
      newSummits: [
        for (final MapEntry(:key, :value) in firstYearBySummit.entries)
          if (value == year) key,
      ]..sort(),
      leadShare: stats.leadShare,
      hardestLead: stats.hardestLead,
      areas: stats.areas,
      milestone: SummitMilestone.of(firstYearBySummit.length),
    );
  }

  /// Every tour of the log, used by [climbingDays] and [anniversaries].
  final List<TourBookEntry> entries;

  final int year;
  final int tours;

  /// Distinct summits climbed in [year].
  final int summits;

  /// Newest tour of all years, or null when the log is empty.
  final TourBookEntry? latest;

  /// Summits whose first ever tour falls into [year].
  final List<String> newSummits;

  /// Share of tours in [year] with style vorstieg or rotpunkt, 0..1.
  final double leadShare;

  /// Hardest vorstieg/rotpunkt grade of [year], null when there is none.
  final SaxonGrade? hardestLead;

  /// Tours and summits per climbing area of [year], most tours first.
  final List<AreaStats> areas;

  /// Distinct summits of all years against the milestone scale.
  final SummitMilestone milestone;

  /// Share of the yearly [goal] (distinct summits of [year]) reached, 0..1.
  /// No goal or a non-positive goal gives 0.
  double goalProgress(int? goal) =>
      goal == null || goal <= 0 ? 0 : (summits / goal).clamp(0.0, 1.0);

  /// Tour count per calendar day for [weeks] Monday-based weeks, oldest
  /// first. The last week is the one containing [today]; days after [today]
  /// count 0.
  List<int> climbingDays(DateTime today, {int weeks = 17}) {
    final day = DateTime(today.year, today.month, today.day);
    final start = DateTime(
      day.year,
      day.month,
      day.day - (day.weekday - 1) - (weeks - 1) * 7,
    );
    final counts = <DateTime, int>{};
    for (final e in entries) {
      counts.update(e.tour.date, (n) => n + 1, ifAbsent: () => 1);
    }
    final result = <int>[];
    for (var i = 0; i < weeks * 7; i++) {
      final d = DateTime(start.year, start.month, start.day + i);
      result.add(d.isAfter(day) ? 0 : (counts[d] ?? 0));
    }
    return result;
  }

  /// Tours from earlier years on the same month and day as [today], newest
  /// first. Matching the day exactly means 29 February only shows on 29
  /// February, never on 28 February of a non-leap year.
  List<TourBookEntry> anniversaries(DateTime today) {
    final matches = [
      for (final e in entries)
        if (e.tour.date.year < today.year &&
            e.tour.date.month == today.month &&
            e.tour.date.day == today.day)
          e,
    ];
    matches.sort(
      (a, b) => a.tour.date != b.tour.date
          ? b.tour.date.compareTo(a.tour.date)
          : b.tour.id.compareTo(a.tour.id),
    );
    return matches;
  }
}

/// Summit-count milestones: 10, 25, 50, then every 50.
class SummitMilestone {
  const SummitMilestone({
    required this.total,
    required this.reached,
    required this.next,
  });

  factory SummitMilestone.of(int total) => SummitMilestone(
    total: total,
    reached: _reached(total),
    next: _next(total),
  );

  static const _fixed = [10, 25, 50];

  /// Current number of distinct summits.
  final int total;

  /// Highest milestone at or below [total], null below 10.
  final int? reached;

  /// Lowest milestone above [total].
  final int next;

  static int? _reached(int n) {
    if (n < _fixed.first) return null;
    if (n >= 50) return n ~/ 50 * 50;
    return _fixed.lastWhere((m) => m <= n);
  }

  static int _next(int n) {
    for (final m in _fixed) {
      if (m > n) return m;
    }
    return (n ~/ 50 + 1) * 50;
  }
}
