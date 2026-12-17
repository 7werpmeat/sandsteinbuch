import '../../../core/brand/logo_palette.dart';
import 'app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  Future<AppSettings> load();

  Future<void> setTheme(AppThemeChoice theme);

  Future<void> setLanguage(String? languageCode);

  Future<void> setDisplayName(String name);

  Future<void> setYearlyGoal(int? goal);

  Future<void> setLogoPalette(LogoPalette palette);
}
