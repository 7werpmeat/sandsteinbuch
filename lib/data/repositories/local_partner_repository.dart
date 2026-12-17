import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../../features/log/domain/partner.dart';
import '../../features/log/domain/partner_repository.dart';

class LocalPartnerRepository implements PartnerRepository {
  const LocalPartnerRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Partner>> watchAll() =>
      _database.watchQuery(getAllPartners, tables: const {'partners'});

  @override
  Future<List<Partner>> getAllPartners() async {
    final rows = await _database
        .customSelect('SELECT * FROM partners ORDER BY name')
        .get();
    return [
      for (final row in rows)
        Partner(id: row.read<int>('id'), name: row.read<String>('name')),
    ];
  }

  @override
  Future<int> createPartner(String name) async {
    final id = await _database.customInsert(
      'INSERT INTO partners (name) VALUES (?)',
      variables: [Variable.withString(name)],
    );
    _database.notifyUpdates({const TableUpdate('partners')});
    return id;
  }

  @override
  Future<void> renamePartner(int partnerId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be blank');
    }
    await _database.customUpdate(
      'UPDATE partners SET name = ? WHERE id = ?',
      variables: [Variable.withString(trimmed), Variable.withInt(partnerId)],
      updates: {},
    );
    _notify();
  }

  @override
  Future<void> deletePartner(int partnerId) async {
    // tour_partners rows go via ON DELETE CASCADE; tours are untouched.
    await _database.customStatement('DELETE FROM partners WHERE id = ?', [
      partnerId,
    ]);
    _notify();
  }

  void _notify() => _database.notifyUpdates({
    const TableUpdate('partners'),
    const TableUpdate('tour_partners'),
  });
}
