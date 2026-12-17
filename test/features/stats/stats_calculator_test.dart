import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/features/log/domain/partner.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/domain/tour_book_entry.dart';
import 'package:gipfelbuch/features/routes/domain/climbing_route.dart';
import 'package:gipfelbuch/features/stats/domain/stats_calculator.dart';

const _anna = Partner(id: 1, name: 'Anna');
const _ben = Partner(id: 2, name: 'Ben');

TourBookEntry _entry({
  required int id,
  required String date,
  String summit = 'Watzmann',
  String area = 'Elbsandstein',
  String grade = 'VI',
  TourStyle style = TourStyle.vorstieg,
  List<Partner> partners = const [],
}) {
  return TourBookEntry(
    tour: Tour(
      id: id,
      routeId: id,
      date: DateTime.parse(date),
      style: style,
      notes: '',
    ),
    route: ClimbingRoute(
      id: id,
      name: 'Route $id',
      summit: summit,
      area: area,
      grade: grade,
      description: '',
    ),
    partners: partners,
  );
}

/// 2025: e1-e3, 2026: e4-e6. e6 has the invalid grade 'VIId'.
List<TourBookEntry> _fixture() => [
  _entry(
    id: 1,
    date: '2025-05-10',
    grade: 'VI',
    style: TourStyle.vorstieg,
    partners: const [_anna],
  ),
  _entry(
    id: 2,
    date: '2025-06-14',
    grade: 'VIIa',
    style: TourStyle.nachstieg,
    partners: const [_anna, _ben],
  ),
  _entry(
    id: 3,
    date: '2025-08-01',
    summit: 'Falkenstein',
    area: 'Schrammsteine',
    grade: 'IV',
    style: TourStyle.alleingang,
  ),
  _entry(
    id: 4,
    date: '2026-03-07',
    summit: 'Zugspitze',
    area: 'Wetterstein',
    grade: 'VIIa',
    style: TourStyle.rotpunkt,
    partners: const [_ben],
  ),
  _entry(
    id: 5,
    date: '2026-11-09',
    summit: 'Zugspitze',
    area: 'Wetterstein',
    grade: 'VIIIa',
    style: TourStyle.vorstieg,
    partners: const [_ben],
  ),
  _entry(
    id: 6,
    date: '2026-11-15',
    summit: 'Alpspitze',
    area: 'Wetterstein',
    grade: 'VIId',
    style: TourStyle.rotpunkt,
    partners: const [_anna, _ben],
  ),
];

List<String> _grades(List<GradeCount> list) => [
  for (final g in list) '${g.grade.label}:${g.count}',
];

List<String> _areas(List<AreaStats> list) => [
  for (final a in list) '${a.area}:${a.tours}:${a.summits}',
];

List<String> _partners(List<PartnerStats> list) => [
  for (final p in list) '${p.partner.name}:${p.tours}',
];

void main() {
  test('empty log gives zero values, empty lists and null grades', () {
    final calc = StatsCalculator(const []);
    final s = calc.forYear(null);

    expect(calc.years, isEmpty);
    expect(s.year, isNull);
    expect(s.tours, 0);
    expect(s.summits, 0);
    expect(s.leadShare, 0.0);
    expect(s.toursPerMonth, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
    expect(s.weekdayCounts, [0, 0, 0, 0, 0, 0, 0]);
    expect(s.gradeDistribution, isEmpty);
    expect(s.leadPyramid, isEmpty);
    expect(s.invalidGradeTours, 0);
    expect(s.hardestLead, isNull);
    expect(s.mostFrequentGrade, isNull);
    expect(s.hardestLeadPerYear, isEmpty);
    expect(s.areas, isEmpty);
    expect(s.partnerRanking, isEmpty);
    expect(s.styleDistribution, {
      TourStyle.vorstieg: 0,
      TourStyle.nachstieg: 0,
      TourStyle.rotpunkt: 0,
      TourStyle.alleingang: 0,
    });
  });

  test('years are distinct and newest first', () {
    final calc = StatsCalculator([
      _entry(id: 1, date: '2024-04-01'),
      _entry(id: 2, date: '2026-05-01'),
      _entry(id: 3, date: '2025-06-01'),
      _entry(id: 4, date: '2026-07-01'),
    ]);

    expect(calc.years, [2026, 2025, 2024]);
  });

  test('forYear(2025) overview values', () {
    final s = StatsCalculator(_fixture()).forYear(2025);

    expect(s.year, 2025);
    expect(s.tours, 3);
    expect(s.summits, 2);
    expect(s.leadShare, closeTo(0.3333, 0.0001));
    expect(s.toursPerMonth, [0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0]);
    expect(s.weekdayCounts, [0, 0, 0, 0, 1, 2, 0]);
    expect(s.invalidGradeTours, 0);
    expect(s.styleDistribution, {
      TourStyle.vorstieg: 1,
      TourStyle.nachstieg: 1,
      TourStyle.rotpunkt: 0,
      TourStyle.alleingang: 1,
    });
  });

  test('forYear(2025) grade values', () {
    final s = StatsCalculator(_fixture()).forYear(2025);

    expect(_grades(s.gradeDistribution), ['IV:1', 'VI:1', 'VIIa:1']);
    expect(_grades(s.leadPyramid), ['VI:1']);
    expect(s.hardestLead?.label, 'VI');
    expect(s.mostFrequentGrade?.label, 'VIIa');
    expect(
      s.hardestLeadPerYear.map((year, grade) => MapEntry(year, grade.label)),
      {2025: 'VI'},
    );
  });

  test('forYear(2025) areas and partners', () {
    final s = StatsCalculator(_fixture()).forYear(2025);

    expect(_areas(s.areas), ['Elbsandstein:2:1', 'Schrammsteine:1:1']);
    expect(_partners(s.partnerRanking), ['Anna:2', 'Ben:1']);
  });

  test('forYear(2026) overview values', () {
    final s = StatsCalculator(_fixture()).forYear(2026);

    expect(s.year, 2026);
    expect(s.tours, 3);
    expect(s.summits, 2);
    expect(s.leadShare, 1.0);
    expect(s.toursPerMonth, [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 2, 0]);
    expect(s.weekdayCounts, [1, 0, 0, 0, 0, 1, 1]);
    expect(s.invalidGradeTours, 1);
    expect(s.styleDistribution, {
      TourStyle.vorstieg: 1,
      TourStyle.nachstieg: 0,
      TourStyle.rotpunkt: 2,
      TourStyle.alleingang: 0,
    });
  });

  test('forYear(2026) grade values', () {
    final s = StatsCalculator(_fixture()).forYear(2026);

    expect(_grades(s.gradeDistribution), ['VIIa:1', 'VIIIa:1']);
    expect(_grades(s.leadPyramid), ['VIIIa:1', 'VIIa:1']);
    expect(s.hardestLead?.label, 'VIIIa');
    expect(s.mostFrequentGrade?.label, 'VIIIa');
    expect(
      s.hardestLeadPerYear.map((year, grade) => MapEntry(year, grade.label)),
      {2026: 'VIIIa'},
    );
  });

  test('forYear(2026) areas and partners', () {
    final s = StatsCalculator(_fixture()).forYear(2026);

    expect(_areas(s.areas), ['Wetterstein:3:2']);
    expect(_partners(s.partnerRanking), ['Ben:3', 'Anna:1']);
  });

  test('forYear(null) overview values cover all years', () {
    final s = StatsCalculator(_fixture()).forYear(null);

    expect(s.year, isNull);
    expect(s.tours, 6);
    expect(s.summits, 4);
    expect(s.leadShare, closeTo(0.6667, 0.0001));
    expect(s.toursPerMonth, [0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 2, 0]);
    expect(s.weekdayCounts, [1, 0, 0, 0, 1, 3, 1]);
    expect(s.invalidGradeTours, 1);
    expect(s.styleDistribution, {
      TourStyle.vorstieg: 2,
      TourStyle.nachstieg: 1,
      TourStyle.rotpunkt: 2,
      TourStyle.alleingang: 1,
    });
  });

  test('forYear(null) grade values cover all years', () {
    final s = StatsCalculator(_fixture()).forYear(null);

    expect(_grades(s.gradeDistribution), ['IV:1', 'VI:1', 'VIIa:2', 'VIIIa:1']);
    expect(_grades(s.leadPyramid), ['VIIIa:1', 'VIIa:1', 'VI:1']);
    expect(s.hardestLead?.label, 'VIIIa');
    expect(s.mostFrequentGrade?.label, 'VIIa');
    expect(
      s.hardestLeadPerYear.map((year, grade) => MapEntry(year, grade.label)),
      {2025: 'VI', 2026: 'VIIIa'},
    );
  });

  test('forYear(null) areas and partners cover all years', () {
    final s = StatsCalculator(_fixture()).forYear(null);

    expect(_areas(s.areas), [
      'Wetterstein:3:2',
      'Elbsandstein:2:1',
      'Schrammsteine:1:1',
    ]);
    expect(_partners(s.partnerRanking), ['Ben:4', 'Anna:3']);
  });

  test('year without tours gives empty values', () {
    final s = StatsCalculator(_fixture()).forYear(2024);

    expect(s.tours, 0);
    expect(s.leadShare, 0.0);
    expect(s.hardestLead, isNull);
    expect(s.areas, isEmpty);
    expect(s.partnerRanking, isEmpty);
  });

  test('hardestLead ignores heavier nachstieg and alleingang tours', () {
    final s = StatsCalculator([
      _entry(id: 1, date: '2025-05-10', grade: 'VI'),
      _entry(
        id: 2,
        date: '2025-05-11',
        grade: 'XIIc',
        style: TourStyle.nachstieg,
      ),
      _entry(
        id: 3,
        date: '2025-05-12',
        grade: 'Xa',
        style: TourStyle.alleingang,
      ),
    ]).forYear(null);

    expect(s.hardestLead?.label, 'VI');
    expect(s.hardestLeadPerYear.map((y, g) => MapEntry(y, g.label)), {
      2025: 'VI',
    });
    expect(_grades(s.leadPyramid), ['VI:1']);
    expect(_grades(s.gradeDistribution), ['VI:1', 'Xa:1', 'XIIc:1']);
  });

  test('hardestLead is null when there is no lead tour', () {
    final s = StatsCalculator([
      _entry(
        id: 1,
        date: '2025-05-10',
        grade: 'VIIIa',
        style: TourStyle.nachstieg,
      ),
    ]).forYear(2025);

    expect(s.hardestLead, isNull);
    expect(s.hardestLeadPerYear, isEmpty);
    expect(s.leadPyramid, isEmpty);
  });

  test('grades are ordered by scale, not alphabetically', () {
    final s = StatsCalculator([
      _entry(id: 1, date: '2025-05-10', grade: 'IXa'),
      _entry(id: 2, date: '2025-05-11', grade: 'V'),
      _entry(id: 3, date: '2025-05-12', grade: 'VIIa'),
      _entry(id: 4, date: '2025-05-13', grade: 'VI'),
    ]).forYear(null);

    expect(_grades(s.gradeDistribution), ['V:1', 'VI:1', 'VIIa:1', 'IXa:1']);
    expect(_grades(s.leadPyramid), ['IXa:1', 'VIIa:1', 'VI:1', 'V:1']);
  });

  test('invalid grade counts only in invalidGradeTours', () {
    final s = StatsCalculator([
      _entry(
        id: 1,
        date: '2025-05-10',
        grade: 'VIId',
        style: TourStyle.rotpunkt,
      ),
      _entry(id: 2, date: '2025-05-11', grade: 'VI'),
    ]).forYear(null);

    expect(s.tours, 2);
    expect(s.invalidGradeTours, 1);
    expect(_grades(s.gradeDistribution), ['VI:1']);
    expect(_grades(s.leadPyramid), ['VI:1']);
    expect(s.hardestLead?.label, 'VI');
    expect(s.mostFrequentGrade?.label, 'VI');
  });

  test('mostFrequentGrade ties go to the harder grade', () {
    final tied = StatsCalculator([
      _entry(id: 1, date: '2025-05-10', grade: 'VI'),
      _entry(id: 2, date: '2025-05-11', grade: 'VI'),
      _entry(id: 3, date: '2025-05-12', grade: 'VIIa'),
      _entry(id: 4, date: '2025-05-13', grade: 'VIIa'),
      _entry(id: 5, date: '2025-05-14', grade: 'IV'),
    ]).forYear(null);
    final clearWinner = StatsCalculator([
      _entry(id: 1, date: '2025-05-10', grade: 'IV'),
      _entry(id: 2, date: '2025-05-11', grade: 'IV'),
      _entry(id: 3, date: '2025-05-12', grade: 'IV'),
      _entry(id: 4, date: '2025-05-13', grade: 'VI'),
      _entry(id: 5, date: '2025-05-14', grade: 'VI'),
    ]).forYear(null);

    expect(tied.mostFrequentGrade?.label, 'VIIa');
    expect(clearWinner.mostFrequentGrade?.label, 'IV');
  });

  test('areas sort by tours, then name', () {
    final s = StatsCalculator([
      _entry(id: 1, date: '2025-05-10', area: 'Zeta'),
      _entry(id: 2, date: '2025-05-11', area: 'Mitte'),
      _entry(id: 3, date: '2025-05-12', area: 'Mitte'),
      _entry(id: 4, date: '2025-05-13', area: 'Alpha'),
    ]).forYear(null);

    expect(_areas(s.areas), ['Mitte:2:1', 'Alpha:1:1', 'Zeta:1:1']);
  });

  test('summits are distinct and partner ranking handles edge cases', () {
    const zoe = Partner(id: 9, name: 'Zoe');
    const ann = Partner(id: 8, name: 'Ann');
    const bert = Partner(id: 7, name: 'Bert');
    final s = StatsCalculator([
      _entry(id: 1, date: '2025-05-10'),
      _entry(id: 2, date: '2025-05-11', partners: const [zoe, ann]),
      _entry(id: 3, date: '2025-05-12', partners: const [zoe]),
      _entry(id: 4, date: '2025-05-13', partners: const [bert]),
    ]).forYear(null);

    expect(s.summits, 1);
    expect(s.tours, 4);
    expect(_partners(s.partnerRanking), ['Zoe:2', 'Ann:1', 'Bert:1']);
  });

  test('weekdayCounts use Monday as index 0', () {
    final s = StatsCalculator([
      _entry(id: 1, date: '2026-11-09'),
      _entry(id: 2, date: '2026-11-15'),
    ]).forYear(2026);

    expect(s.weekdayCounts, [1, 0, 0, 0, 0, 0, 1]);
  });
}
