import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/features/home/domain/start_summary.dart';
import 'package:gipfelbuch/features/log/domain/tour.dart';
import 'package:gipfelbuch/features/log/domain/tour_book_entry.dart';
import 'package:gipfelbuch/features/routes/domain/climbing_route.dart';

TourBookEntry _entry(int id, DateTime date, String summit) {
  return TourBookEntry(
    tour: Tour(
      id: id,
      routeId: id,
      date: date,
      style: TourStyle.vorstieg,
      notes: '',
    ),
    route: ClimbingRoute(
      id: id,
      name: 'Weg $id',
      summit: summit,
      area: 'Gebiet',
      grade: 'V',
      description: '',
    ),
    partners: const [],
  );
}

void main() {
  test('empty log gives zero figures and no latest tour', () {
    final summary = StartSummary.fromEntries(const [], 2026);

    expect(summary.tours, 0);
    expect(summary.summits, 0);
    expect(summary.latest, isNull);
    expect(summary.newSummits, isEmpty);
  });

  test('counts tours, distinct summits of the year only', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2025, 6, 1), 'Turm A'),
      _entry(2, DateTime(2026, 3, 1), 'Turm A'),
      _entry(3, DateTime(2026, 4, 1), 'Turm A'),
      _entry(4, DateTime(2026, 5, 1), 'Turm B'),
    ], 2026);

    expect(summary.tours, 3);
    expect(summary.summits, 2);
  });

  test('new summits are those first climbed in the year', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2025, 6, 1), 'Turm A'),
      _entry(2, DateTime(2026, 3, 1), 'Turm A'),
      _entry(3, DateTime(2026, 4, 1), 'Turm C'),
      _entry(4, DateTime(2026, 5, 1), 'Turm B'),
    ], 2026);

    expect(summary.newSummits, ['Turm B', 'Turm C']);
  });

  test('latest tour is the newest date, ties broken by higher id', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2026, 5, 1), 'Turm A'),
      _entry(3, DateTime(2026, 9, 14), 'Turm B'),
      _entry(2, DateTime(2026, 9, 14), 'Turm C'),
    ], 2026);

    expect(summary.latest!.tour.id, 3);
  });

  test('yearly goal compares against distinct summits of the year', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2025, 6, 1), 'Turm A'), // other year
      _entry(2, DateTime(2026, 3, 1), 'Turm A'),
      _entry(3, DateTime(2026, 4, 1), 'Turm A'), // same summit again
      _entry(4, DateTime(2026, 5, 1), 'Turm B'),
    ], 2026);

    expect(summary.summits, 2);
    expect(summary.goalProgress(4), 0.5);
    expect(summary.goalProgress(2), 1.0);
    expect(summary.goalProgress(1), 1.0); // capped
    expect(summary.goalProgress(null), 0.0);
    expect(summary.goalProgress(0), 0.0);
  });

  test('lead share, hardest lead and areas come from the year stats', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2026, 3, 1), 'Turm A'),
    ], 2026);

    expect(summary.leadShare, 1.0);
    expect(summary.hardestLead!.label, 'V');
    expect(summary.areas.single.area, 'Gebiet');
    expect(summary.areas.single.summits, 1);
  });

  test('climbing days cover 17 Monday weeks ending in the week of today', () {
    // 2026-11-11 is a Wednesday; its week starts Monday 2026-11-09.
    final today = DateTime(2026, 11, 11, 18, 30);
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2026, 7, 20), 'Turm A'), // Monday, first column
      _entry(2, DateTime(2026, 11, 9), 'Turm A'),
      _entry(3, DateTime(2026, 11, 11), 'Turm A'),
      _entry(4, DateTime(2026, 11, 11), 'Turm B'),
      _entry(5, DateTime(2026, 11, 12), 'Turm A'), // after today
    ], 2026);

    final days = summary.climbingDays(today);

    expect(days, hasLength(17 * 7));
    expect(days.first, 1);
    expect(days[112], 1); // 2026-11-09
    expect(days[114], 2); // today, time of day ignored
    expect(days[115], 0); // 2026-11-12 is after today
    expect(days.last, 0); // Sunday 2026-11-15
    expect(days.reduce((a, b) => a + b), 4); // tours after today excluded
  });

  test('anniversaries match month and day of earlier years, newest first', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2019, 6, 3), 'Turm A'),
      _entry(2, DateTime(2021, 6, 3), 'Turm A'),
      _entry(3, DateTime(2026, 6, 3), 'Turm A'), // same year, not earlier
      _entry(4, DateTime(2021, 6, 4), 'Turm A'), // other day
    ], 2026);

    final ids = summary
        .anniversaries(DateTime(2026, 6, 3))
        .map((e) => e.tour.id)
        .toList();

    expect(ids, [2, 1]);
  });

  test('29 February only matches 29 February, not 28 February', () {
    final summary = StartSummary.fromEntries([
      _entry(1, DateTime(2024, 2, 29), 'Turm A'),
      _entry(2, DateTime(2024, 2, 28), 'Turm A'),
      _entry(3, DateTime(2025, 2, 28), 'Turm A'),
    ], 2026);

    expect(
      summary
          .anniversaries(DateTime(2028, 2, 29))
          .map((e) => e.tour.id)
          .toList(),
      [1],
    );
    expect(
      summary
          .anniversaries(DateTime(2026, 2, 28))
          .map((e) => e.tour.id)
          .toList(),
      [3, 2],
    );
  });

  test('summit milestones: reached and next, all years counted', () {
    final all = [
      for (var i = 0; i < 101; i++) _entry(i + 1, DateTime(2026, 1), 'Turm $i'),
    ];
    SummitMilestone milestoneFor(int count) =>
        StartSummary.fromEntries(all.take(count).toList(), 2026).milestone;

    final nine = milestoneFor(9);
    expect(nine.total, 9);
    expect(nine.reached, isNull);
    expect(nine.next, 10);

    expect(milestoneFor(10).reached, 10);
    expect(milestoneFor(10).next, 25);
    expect(milestoneFor(24).reached, 10);
    expect(milestoneFor(24).next, 25);
    expect(milestoneFor(25).reached, 25);
    expect(milestoneFor(25).next, 50);
    expect(milestoneFor(100).reached, 100);
    expect(milestoneFor(100).next, 150);
    expect(milestoneFor(101).reached, 100);
    expect(milestoneFor(101).next, 150);

    // A tour of an earlier year on a new summit counts towards the total.
    final withOlder = StartSummary.fromEntries([
      ...all.take(9),
      _entry(200, DateTime(2020, 5, 5), 'Turm X'),
    ], 2026);
    expect(withOlder.milestone.total, 10);
    expect(withOlder.milestone.reached, 10);
  });

  test('empty log gives empty calendar, anniversaries and milestone', () {
    final summary = StartSummary.fromEntries(const [], 2026);

    expect(summary.climbingDays(DateTime(2026, 11, 11)), everyElement(0));
    expect(summary.anniversaries(DateTime(2026, 11, 11)), isEmpty);
    expect(summary.milestone.total, 0);
    expect(summary.milestone.reached, isNull);
    expect(summary.milestone.next, 10);
    expect(summary.leadShare, 0.0);
    expect(summary.hardestLead, isNull);
    expect(summary.areas, isEmpty);
  });
}
