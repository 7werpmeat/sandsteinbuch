import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_partner_repository.dart';
import 'package:gipfelbuch/data/repositories/local_tour_repository.dart';

void main() {
  test('deleting a partner keeps its linked tour intact', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final tours = LocalTourRepository(database);
    final partners = LocalPartnerRepository(database);

    // Seed: tour 1 is linked to partner 1 (Beispielpartner).
    final before = (await tours.watchById(1).first)!;
    expect(before.partners.map((p) => p.id), [1]);

    await partners.deletePartner(1);

    final after = (await tours.watchById(1).first)!;
    expect(after.tour.routeId, before.tour.routeId);
    expect(after.tour.date, before.tour.date);
    expect(after.tour.style, before.tour.style);
    expect(after.tour.notes, before.tour.notes);
    expect(after.partners, isEmpty);

    final links = await database
        .customSelect('SELECT COUNT(*) AS c FROM tour_partners')
        .getSingle();
    expect(links.read<int>('c'), 0);
    expect(
      (await partners.getAllPartners()).map((p) => p.id),
      isNot(contains(1)),
    );
  });

  test('renaming a partner changes its name', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final partners = LocalPartnerRepository(database);

    await partners.renamePartner(1, 'Umbenannt');

    final all = await partners.getAllPartners();
    expect(all.single.id, 1);
    expect(all.single.name, 'Umbenannt');
  });

  test('renaming trims the name and rejects a blank one', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    final partners = LocalPartnerRepository(database);

    await partners.renamePartner(1, '  Getrimmt  ');
    expect((await partners.getAllPartners()).single.name, 'Getrimmt');

    for (final blank in ['', '   ']) {
      await expectLater(
        partners.renamePartner(1, blank),
        throwsA(isA<ArgumentError>()),
      );
    }
    expect((await partners.getAllPartners()).single.name, 'Getrimmt');
  });
}
