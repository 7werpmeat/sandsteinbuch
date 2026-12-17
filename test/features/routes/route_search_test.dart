import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_route_repository.dart';
import 'package:gipfelbuch/features/routes/domain/route_search_query.dart';
import 'package:gipfelbuch/features/routes/domain/saxon_grade.dart';

void main() {
  late AppDatabase database;
  late LocalRouteRepository repository;

  setUp(() async {
    database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    repository = LocalRouteRepository(database);
    // Extra route with a broken grade to prove defined behaviour (P03-A2).
    await database.customInsert(
      "INSERT INTO routes (name, summit, area, grade, description) "
      "VALUES ('Kaputtweg', 'Beispielturm', 'Beispielgebiet Nord', ?, '')",
      variables: [Variable.withString('VIId')],
    );
  });
  tearDown(() => database.close());

  Future<List<String>> names(RouteSearchQuery query) async => [
    for (final route in await repository.search(query)) route.name,
  ];

  test('empty query returns all routes sorted by name', () async {
    final result = await names(const RouteSearchQuery());
    expect(result, hasLength(15));
    expect(result.first, 'Beispieldach');
    expect(result.last, 'Kaputtweg');
  });

  test('text matches name or summit, case-insensitive', () async {
    expect(await names(const RouteSearchQuery(text: 'RISS')), ['Beispielriss']);
    expect(await names(const RouteSearchQuery(text: 'beispielturm')), [
      'Beispielkamin',
      'Beispielkante',
      'Kaputtweg',
    ]);
    expect(await names(const RouteSearchQuery(text: 'überhang')), [
      'Beispielüberhang',
    ]);
    expect(await names(const RouteSearchQuery(text: 'gibtsnicht')), isEmpty);
  });

  test('area filter returns only that area', () async {
    expect(await names(const RouteSearchQuery(area: 'Beispielgebiet Süd')), [
      'Beispieldach',
      'Beispielpfeiler',
      'Beispielquergang',
      'Beispielverschneidung',
    ]);
  });

  test('grade range is inclusive and uses the Saxon scale', () async {
    final query = RouteSearchQuery(
      minGrade: SaxonGrade.parse('VI'),
      maxGrade: SaxonGrade.parse('VIIIa'),
      sort: RouteSort.grade,
    );
    expect(await names(query), [
      'Beispielverschneidung', // VI
      'Beispieldach', // VIIa
      'Beispielquergang', // VIIb
      'Beispielpfeiler', // VIIc
      'Beispielwulst', // VIIIa
    ]);
  });

  test('only a lower bound excludes broken grades', () async {
    final result = await names(
      RouteSearchQuery(minGrade: SaxonGrade.parse('IXb')),
    );
    expect(result, ['Beispielgrat', 'Beispielwand', 'Beispielüberhang']);
  });

  test('text, area and grade filters combine', () async {
    final query = RouteSearchQuery(
      text: 'beispiel',
      area: 'Beispielgebiet West',
      minGrade: SaxonGrade.parse('VIIIc'),
      maxGrade: SaxonGrade.parse('Xa'),
      sort: RouteSort.grade,
    );
    expect(await names(query), [
      'Beispielschuppe',
      'Beispielüberhang',
      'Beispielgrat',
    ]);
    expect(
      await names(RouteSearchQuery(text: 'kante', area: 'Beispielgebiet Süd')),
      isEmpty,
    );
  });

  test('grade sort puts broken grades last', () async {
    final result = await repository.search(
      const RouteSearchQuery(text: 'beispielturm', sort: RouteSort.grade),
    );
    expect([for (final r in result) r.grade], ['I', 'II', 'VIId']);
  });

  test('areas and grades are distinct and ordered', () async {
    expect(await repository.areas(), [
      'Beispielgebiet',
      'Beispielgebiet Nord',
      'Beispielgebiet Süd',
      'Beispielgebiet West',
    ]);
    final grades = await repository.grades();
    expect(grades.first, 'I');
    expect(grades.sublist(grades.length - 2), ['XIc', 'VIId']);
  });
}
