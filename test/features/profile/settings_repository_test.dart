import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/core/brand/logo_palette.dart';
import 'package:gipfelbuch/data/db/app_database.dart';
import 'package:gipfelbuch/data/repositories/local_settings_repository.dart';
import 'package:gipfelbuch/features/profile/domain/app_settings.dart';

void main() {
  test(
    'theme, language, name and goal survive reopening the database',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gipfelbuch-p05-',
      );
      final file = File('${directory.path}/gipfelbuch.sqlite');
      var database = AppDatabase(
        seedSampleData: true,
        executor: NativeDatabase(file),
      );
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      final settings = LocalSettingsRepository(database);
      await settings.setTheme(AppThemeChoice.dark);
      await settings.setLanguage('en');
      await settings.setDisplayName('  Anna Berg ');
      await settings.setYearlyGoal(20);
      await settings.setLogoPalette(LogoPalette.abend);

      await database.close();
      database = AppDatabase(
        seedSampleData: true,
        executor: NativeDatabase(file),
      );
      final saved = await LocalSettingsRepository(database).load();

      expect(saved.theme, AppThemeChoice.dark);
      expect(saved.languageCode, 'en');
      expect(saved.displayName, 'Anna Berg');
      expect(saved.yearlyGoal, 20);
      expect(saved.logoPalette, LogoPalette.abend);
    },
  );

  test('corrupt stored values fall back to defaults', () async {
    final database = AppDatabase(
      seedSampleData: true,
      executor: NativeDatabase.memory(),
    );
    addTearDown(database.close);
    await database.customStatement(
      "INSERT INTO settings (key, value) VALUES "
      "('theme', 'xyz'), ('language', 'fr'), ('goal', '-3'), ('logo', 'pink')",
    );

    final saved = await LocalSettingsRepository(database).load();

    expect(saved.theme, AppThemeChoice.system);
    expect(saved.languageCode, isNull);
    expect(saved.displayName, '');
    expect(saved.yearlyGoal, isNull);
    expect(saved.logoPalette, LogoPalette.wald);
  });
}
