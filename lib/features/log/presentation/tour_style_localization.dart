import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/tour.dart';

String tourStyleLabel(AppLocalizations l10n, TourStyle style) {
  return switch (style) {
    TourStyle.vorstieg => l10n.tourStyleVorstieg,
    TourStyle.nachstieg => l10n.tourStyleNachstieg,
    TourStyle.rotpunkt => l10n.tourStyleRotpunkt,
    TourStyle.alleingang => l10n.tourStyleAlleingang,
  };
}
