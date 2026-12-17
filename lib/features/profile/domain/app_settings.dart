import '../../../core/brand/logo_palette.dart';

enum AppThemeChoice { system, light, dark }

/// Local, per-device settings (P05). No account, nothing leaves the device.
class AppSettings {
  const AppSettings({
    this.theme = AppThemeChoice.system,
    this.languageCode,
    this.displayName = '',
    this.yearlyGoal,
    this.logoPalette = LogoPalette.wald,
  });

  final AppThemeChoice theme;

  /// `de`, `en` or `null` for the device language.
  final String? languageCode;
  final String displayName;

  /// Summits per year; `null` when no goal is set.
  final int? yearlyGoal;

  final LogoPalette logoPalette;
}
