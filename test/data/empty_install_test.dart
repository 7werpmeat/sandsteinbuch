import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/data/db/app_database.dart';

void main() {
  test('a new install starts without sample data', () async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(db.close);

    for (final table in ['routes', 'tours', 'partners', 'tour_partners']) {
      final row = await db
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle();
      expect(row.read<int>('n'), 0, reason: table);
    }
  });
}
