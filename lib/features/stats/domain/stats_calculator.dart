import '../../log/domain/partner.dart';
import '../../log/domain/tour.dart';
import '../../log/domain/tour_book_entry.dart';
import '../../routes/domain/saxon_grade.dart';

/// Number of tours that share one Saxon grade.
class GradeCount {
  const GradeCount(this.grade, this.count);

  final SaxonGrade grade;
  final int count;
}

/// Tours and distinct summits of one climbing area.
class AreaStats {
  const AreaStats({
    required this.area,
    required this.tours,
    required this.summits,
  });

  final String area;
  final int tours;
  final int summits;
}

/// Number of tours done with one partner.
class PartnerStats {
  const PartnerStats({required this.partner, required this.tours});

  final Partner partner;
  final int tours;
}

/// All statistics for one year, or for all years when [year] is null.
class StatsSnapshot {
  const StatsSnapshot({
    required this.year,
    required this.tours,
    required this.summits,
    required this.leadShare,
    required this.toursPerMonth,
    required this.gradeDistribution,
    required this.leadPyramid,
    required this.invalidGradeTours,
    required this.hardestLead,
    required this.mostFrequentGrade,
    required this.hardestLeadPerYear,
    required this.areas,
    required this.partnerRanking,
    required this.weekdayCounts,
    required this.styleDistribution,
  });

  final int? year;
  final int tours;

  /// Distinct summits (`route.summit`).
  final int summits;

  /// Share of tours with style vorstieg or rotpunkt, 0..1; 0.0 without tours.
  final double leadShare;

  /// Always 12 entries, index 0 = January.
  final List<int> toursPerMonth;

  /// All tours with a valid grade, easiest first.
  final List<GradeCount> gradeDistribution;

  /// Lead tours (vorstieg/rotpunkt) with a valid grade, hardest first.
  final List<GradeCount> leadPyramid;

  /// Tours with an unparseable grade; they count in no grade statistic.
  final int invalidGradeTours;

  /// Hardest vorstieg/rotpunkt grade, null when there is none.
  final SaxonGrade? hardestLead;

  /// Most frequent grade over all tours, ties go to the harder grade.
  final SaxonGrade? mostFrequentGrade;

  /// Year to hardest lead of that year; only years with a lead.
  final Map<int, SaxonGrade> hardestLeadPerYear;

  /// Sorted by tours descending, then name ascending.
  final List<AreaStats> areas;

  /// Sorted by tours descending, then name ascending.
  final List<PartnerStats> partnerRanking;

  /// 7 entries, index 0 = Monday.
  final List<int> weekdayCounts;

  /// All four styles as keys, also when 0.
  final Map<TourStyle, int> styleDistribution;
}

/// Computes [StatsSnapshot]s from the tour log. Pure Dart, no I/O.
class StatsCalculator {
  const StatsCalculator(this.entries);

  final List<TourBookEntry> entries;

  /// Distinct tour years, newest first.
  List<int> get years {
    final years = {for (final e in entries) e.tour.date.year}.toList();
    years.sort((a, b) => b.compareTo(a));
    return years;
  }

  /// Statistics for [year], or for all tours when [year] is null.
  StatsSnapshot forYear(int? year) {
    final scope = [
      for (final e in entries)
        if (year == null || e.tour.date.year == year) e,
    ];

    final summits = <String>{};
    var leadTours = 0;
    var invalidGradeTours = 0;
    SaxonGrade? hardestLead;
    final toursPerMonth = List<int>.filled(12, 0);
    final weekdayCounts = List<int>.filled(7, 0);
    final styleDistribution = {for (final s in TourStyle.values) s: 0};
    final gradeCounts = <SaxonGrade, int>{};
    final leadCounts = <SaxonGrade, int>{};
    final hardestLeadPerYear = <int, SaxonGrade>{};
    final areaTours = <String, int>{};
    final areaSummits = <String, Set<String>>{};
    final partnerTours = <int, int>{};
    final partnerNames = <int, String>{};

    for (final e in scope) {
      final lead = _isLead(e.tour.style);
      final grade = SaxonGrade.tryParse(e.route.grade);
      summits.add(e.route.summit);
      if (lead) leadTours++;
      styleDistribution[e.tour.style] = styleDistribution[e.tour.style]! + 1;
      toursPerMonth[e.tour.date.month - 1]++;
      weekdayCounts[e.tour.date.weekday - 1]++;
      areaTours.update(e.route.area, (n) => n + 1, ifAbsent: () => 1);
      areaSummits.putIfAbsent(e.route.area, () => {}).add(e.route.summit);
      final partnerIds = <int>{};
      for (final p in e.partners) {
        if (!partnerIds.add(p.id)) continue;
        partnerNames[p.id] = p.name;
        partnerTours.update(p.id, (n) => n + 1, ifAbsent: () => 1);
      }

      if (grade == null) {
        invalidGradeTours++;
        continue;
      }
      gradeCounts.update(grade, (n) => n + 1, ifAbsent: () => 1);
      if (!lead) continue;
      leadCounts.update(grade, (n) => n + 1, ifAbsent: () => 1);
      if (hardestLead == null || grade > hardestLead) hardestLead = grade;
      final best = hardestLeadPerYear[e.tour.date.year];
      if (best == null || grade > best) {
        hardestLeadPerYear[e.tour.date.year] = grade;
      }
    }

    final gradesAsc = gradeCounts.keys.toList()..sort();
    final leadsDesc = leadCounts.keys.toList()..sort((a, b) => b.compareTo(a));

    SaxonGrade? mostFrequent;
    var mostFrequentCount = 0;
    for (final MapEntry(:key, :value) in gradeCounts.entries) {
      if (mostFrequent == null ||
          value > mostFrequentCount ||
          (value == mostFrequentCount && key > mostFrequent)) {
        mostFrequent = key;
        mostFrequentCount = value;
      }
    }

    final areas =
        [
          for (final area in areaTours.keys)
            AreaStats(
              area: area,
              tours: areaTours[area]!,
              summits: areaSummits[area]!.length,
            ),
        ]..sort(
          (a, b) => a.tours != b.tours
              ? b.tours.compareTo(a.tours)
              : a.area.compareTo(b.area),
        );

    final partnerRanking =
        [
          for (final id in partnerTours.keys)
            PartnerStats(
              partner: Partner(id: id, name: partnerNames[id]!),
              tours: partnerTours[id]!,
            ),
        ]..sort(
          (a, b) => a.tours != b.tours
              ? b.tours.compareTo(a.tours)
              : a.partner.name.compareTo(b.partner.name),
        );

    return StatsSnapshot(
      year: year,
      tours: scope.length,
      summits: summits.length,
      leadShare: scope.isEmpty ? 0.0 : leadTours / scope.length,
      toursPerMonth: toursPerMonth,
      gradeDistribution: [
        for (final g in gradesAsc) GradeCount(g, gradeCounts[g]!),
      ],
      leadPyramid: [for (final g in leadsDesc) GradeCount(g, leadCounts[g]!)],
      invalidGradeTours: invalidGradeTours,
      hardestLead: hardestLead,
      mostFrequentGrade: mostFrequent,
      hardestLeadPerYear: hardestLeadPerYear,
      areas: areas,
      partnerRanking: partnerRanking,
      weekdayCounts: weekdayCounts,
      styleDistribution: styleDistribution,
    );
  }
}

bool _isLead(TourStyle style) =>
    style == TourStyle.vorstieg || style == TourStyle.rotpunkt;
