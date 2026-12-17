import 'package:drift/drift.dart';

import '../../core/brand/logo_palette.dart';
import '../../features/profile/domain/app_settings.dart';
import '../../features/profile/domain/settings_repository.dart';
import '../db/app_database.dart';

class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<AppSettings> watch() =>
      _database.watchQuery(load, tables: const {'settings'});

  @override
  Future<AppSettings> load() async {
    final rows = await _database.customSelect('SELECT * FROM settings').get();
    final values = {
      for (final row in rows)
        row.read<String>('key'): row.read<String>('value'),
    };
    // Unknown or corrupt values fall back to defaults instead of throwing.
    return AppSettings(
      theme:
          AppThemeChoice.values.asNameMap()[values['theme']] ??
          AppThemeChoice.system,
      languageCode: switch (values['language']) {
        'de' => 'de',
        'en' => 'en',
        _ => null,
      },
      displayName: values['name'] ?? '',
      yearlyGoal: switch (int.tryParse(values['goal'] ?? '')) {
        final goal? when goal > 0 => goal,
        _ => null,
      },
      logoPalette:
          LogoPalette.values.asNameMap()[values['logo']] ?? LogoPalette.wald,
    );
  }

  @override
  Future<void> setTheme(AppThemeChoice theme) => _set('theme', theme.name);

  @override
  Future<void> setLanguage(String? languageCode) =>
      _set('language', languageCode);

  @override
  Future<void> setDisplayName(String name) => _set('name', name.trim());

  @override
  Future<void> setYearlyGoal(int? goal) =>
      _set('goal', goal == null || goal <= 0 ? null : '$goal');

  @override
  Future<void> setLogoPalette(LogoPalette palette) =>
      _set('logo', palette.name);

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      await _database.customStatement('DELETE FROM settings WHERE key = ?', [
        key,
      ]);
    } else {
      await _database.customStatement(
        'INSERT INTO settings (key, value) VALUES (?, ?) '
        'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
        [key, value],
      );
    }
    _database.notifyUpdates({const TableUpdate('settings')});
  }
}
