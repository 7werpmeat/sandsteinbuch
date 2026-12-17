// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Sandsteinbuch';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get startTitle => 'Start';

  @override
  String get routeSearchTitle => 'Wegesuche';

  @override
  String get routeDetailTitle => 'Wegedetail';

  @override
  String get tourCreateTitle => 'Tour eintragen';

  @override
  String get tourBookTitle => 'Tourenbuch';

  @override
  String get tourBookEmpty => 'Noch keine Touren eingetragen.';

  @override
  String get tourBookNoFilterResults => 'Keine Touren entsprechen den Filtern.';

  @override
  String get tourBookClearFiltersAction => 'Filter zurücksetzen';

  @override
  String get tourBookLoadError => 'Touren konnten nicht geladen werden.';

  @override
  String get tourBookNoPartners => 'Keine Partner';

  @override
  String tourBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Touren',
      one: '1 Tour',
    );
    return '$_temp0';
  }

  @override
  String tourBookCountInYear(int count, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Touren',
      one: '1 Tour',
    );
    return '$_temp0 in $year';
  }

  @override
  String get tourYearFilterLabel => 'Jahr';

  @override
  String get tourAllYears => 'Alle Jahre';

  @override
  String get tourStyleFilterLabel => 'Stil';

  @override
  String get tourAllStyles => 'Alle Stile';

  @override
  String get tourEditTitle => 'Tour bearbeiten';

  @override
  String get tourEditAction => 'Bearbeiten';

  @override
  String get tourUpdateAction => 'Änderungen speichern';

  @override
  String get tourUpdateError => 'Die Tour konnte nicht aktualisiert werden.';

  @override
  String get tourDeleteTitle => 'Tour löschen?';

  @override
  String get tourDeleteConfirmation =>
      'Möchtest du diese Tour wirklich löschen?';

  @override
  String get tourDeleteAction => 'Löschen';

  @override
  String get tourDeleteError => 'Die Tour konnte nicht gelöscht werden.';

  @override
  String get tourNotFound => 'Diese Tour wurde nicht gefunden.';

  @override
  String get statisticsTitle => 'Statistik';

  @override
  String get profileTitle => 'Profil';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get navStart => 'Start';

  @override
  String get navSearch => 'Suche';

  @override
  String get navTours => 'Touren';

  @override
  String get navStatistics => 'Statistik';

  @override
  String get navProfile => 'Profil';

  @override
  String get placeholderMessage =>
      'Platzhalter – hier entsteht später die Funktion.';

  @override
  String get tourCreateAction => 'Tour eintragen';

  @override
  String get tourSelectRoute => 'Weg auswählen';

  @override
  String get tourRouteLabel => 'Weg';

  @override
  String get tourDateLabel => 'Datum';

  @override
  String get tourSelectDate => 'Datum auswählen';

  @override
  String get tourStyleLabel => 'Stil';

  @override
  String get tourStyleVorstieg => 'Vorstieg';

  @override
  String get tourStyleNachstieg => 'Nachstieg';

  @override
  String get tourStyleRotpunkt => 'Rotpunkt';

  @override
  String get tourStyleAlleingang => 'Alleingang';

  @override
  String get tourPartnersLabel => 'Partner';

  @override
  String get tourAddPartnerAction => 'Partner hinzufügen';

  @override
  String get tourPartnerNameLabel => 'Name';

  @override
  String get tourPartnerAddError =>
      'Der Partner konnte nicht gespeichert werden.';

  @override
  String get tourPartnersLoadError => 'Partner konnten nicht geladen werden.';

  @override
  String get tourCancelAction => 'Abbrechen';

  @override
  String get tourNotesLabel => 'Notiz (optional)';

  @override
  String get tourSaveAction => 'Tour speichern';

  @override
  String get tourRouteRequired => 'Bitte wähle einen Weg aus.';

  @override
  String get tourDateRequired => 'Bitte wähle ein Datum aus.';

  @override
  String get tourDateFutureError =>
      'Das Datum darf nicht in der Zukunft liegen.';

  @override
  String get tourSaveError =>
      'Die Tour konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get tourRoutesLoadError => 'Wege konnten nicht geladen werden.';

  @override
  String get tourNoRoutesAvailable => 'Es sind keine Wege verfügbar.';

  @override
  String get retryAction => 'Erneut versuchen';

  @override
  String get feedbackAction => 'Feedback';

  @override
  String get loginAction => 'Anmelden';

  @override
  String get returnToAppAction => 'Zur App zurück';

  @override
  String get appearanceTitle => 'Darstellung';

  @override
  String get themeModeLabel => 'Farbschema';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get appLogoTitle => 'App-Logo';

  @override
  String get logoPaletteWald => 'Wald';

  @override
  String get logoPaletteElbe => 'Elbnebel';

  @override
  String get logoPaletteSand => 'Sandstein';

  @override
  String get logoPaletteAbend => 'Abendglühen';

  @override
  String get logoPaletteMoos => 'Moos';

  @override
  String get logoPaletteNacht => 'Gipfelnacht';

  @override
  String get logoPaletteBeere => 'Heidelbeere';

  @override
  String get logoPaletteGranit => 'Granit';

  @override
  String get statsOverview => 'Übersicht';

  @override
  String get statsGrades => 'Grade';

  @override
  String get statsAreas => 'Gebiete';

  @override
  String get statsPartners => 'Partner';

  @override
  String startSeason(String year) {
    return 'Saison $year';
  }

  @override
  String get startStatTours => 'Touren';

  @override
  String get startStatSummits => 'Gipfel';

  @override
  String get startLatestTour => 'Letzte Tour';

  @override
  String startNewSummits(String year) {
    return 'Neue Gipfel $year';
  }

  @override
  String get startNoNewSummits => 'Noch keine neuen Gipfel in diesem Jahr.';

  @override
  String get startEmpty => 'Noch keine Touren. Trag deine erste Tour ein.';

  @override
  String get startLoadError => 'Die Übersicht konnte nicht geladen werden.';

  @override
  String get routeSearchHint => 'Gipfel oder Weg suchen';

  @override
  String get routeAreaFilterLabel => 'Gebiet';

  @override
  String get routeAllAreas => 'Alle Gebiete';

  @override
  String get routeSortName => 'Name';

  @override
  String get routeSortGrade => 'Grad';

  @override
  String get routeSearchNoResults => 'Keine Wege gefunden.';

  @override
  String get routeSampleBadge => 'Beispiel';

  @override
  String get routeGradeLabel => 'Grad';

  @override
  String get routeDescriptionLabel => 'Beschreibung';

  @override
  String get routeTopoPlaceholder => 'Topo folgt später.';

  @override
  String routeAscents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eigene Begehungen',
      one: '1 eigene Begehung',
      zero: 'Noch keine eigene Begehung',
    );
    return '$_temp0';
  }

  @override
  String get routeOwnToursTitle => 'Meine Begehungen';

  @override
  String get routeNotFound => 'Dieser Weg wurde nicht gefunden.';

  @override
  String get routeGradeAll => 'Alle Grade';

  @override
  String routeGradeRange(String from, String to) {
    return 'Grad $from–$to';
  }

  @override
  String routeSortChip(String sort) {
    return 'Sortieren: $sort';
  }

  @override
  String get routeNotClimbedFilter => 'Nicht geklettert';

  @override
  String get routeWatchlistFilter => 'Merkliste';

  @override
  String routeClimbedCount(int count) {
    return '$count× geklettert';
  }

  @override
  String get routeWatchlistAdd => 'Auf die Merkliste';

  @override
  String get routeWatchlistRemove => 'Von der Merkliste nehmen';

  @override
  String get routeSampleFooter =>
      'Beispieldaten · offline · echte Wegedaten folgen (SBB)';

  @override
  String get routeGradeSheetTitle => 'Grad-Bereich';

  @override
  String get doneAction => 'Fertig';

  @override
  String get routeLogTourAction => 'Tour auf diesem Weg eintragen';

  @override
  String get routeClimbedTile => 'geklettert';

  @override
  String get statsAllYears => 'Gesamt';

  @override
  String get statsYearLabel => 'Zeitraum';

  @override
  String get statsAllTime => 'Alle Jahre';

  @override
  String get statsEmpty => 'Keine Touren im gewählten Zeitraum.';

  @override
  String get statsHardestLead => 'schwerster Vorstieg';

  @override
  String get statsLeadShare => 'Vorstieg';

  @override
  String get statsMostFrequentGrade => 'häufigster Grad';

  @override
  String get statsToursPerMonth => 'Touren pro Monat';

  @override
  String get statsGradePyramid => 'Grad-Pyramide (Vorstieg)';

  @override
  String get statsGradeDistribution => 'Verteilung aller Touren';

  @override
  String get statsHardestLeadPerYear => 'Höchster Vorstieg pro Jahr';

  @override
  String statsInvalidGrades(int count) {
    return '$count Touren ohne gültigen Grad';
  }

  @override
  String get statsTopPartner => 'Häufigster Partner';

  @override
  String statsToursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Touren',
      one: '1 Tour',
    );
    return '$_temp0';
  }

  @override
  String statsSummitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gipfel',
      one: '1 Gipfel',
    );
    return '$_temp0';
  }

  @override
  String get statsPartnerRanking => 'Partner-Rangliste';

  @override
  String get statsWeekdays => 'Wochentage';

  @override
  String get statsStyles => 'Stile';

  @override
  String get statsNoPartners => 'Noch keine Touren mit Partnern.';

  @override
  String get statsNone => '–';

  @override
  String get startWelcome => 'Willkommen zurück';

  @override
  String startHello(String name) {
    return 'Hallo, $name';
  }

  @override
  String get startHelloAnonymous => 'Hallo!';

  @override
  String get startGoalTitle => 'Jahresziel';

  @override
  String startGoalProgress(int done, int goal) {
    return '$done von $goal Gipfeln';
  }

  @override
  String get startGoalReached => 'Ziel erreicht!';

  @override
  String get startGoalNotSet =>
      'Setze dir ein Jahresziel: wie viele Gipfel willst du dieses Jahr besteigen?';

  @override
  String get startGoalSetAction => 'Ziel setzen';

  @override
  String get startRepeatAction => 'Nochmal';

  @override
  String get startRepeatDone => 'Tour mit heutigem Datum eingetragen.';

  @override
  String get profileLocalHint => 'Lokales Profil, kein Konto';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNamePlaceholder => 'Dein Name';

  @override
  String get profileEditName => 'Namen ändern';

  @override
  String get profilePartnersTitle => 'Kletterpartner';

  @override
  String get profileNoPartners => 'Noch keine Partner.';

  @override
  String get profileRenameAction => 'Umbenennen';

  @override
  String get profileRenameTitle => 'Partner umbenennen';

  @override
  String get profileDeletePartnerTitle => 'Partner löschen?';

  @override
  String profileDeletePartnerLinked(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Touren',
      one: '1 Tour',
    );
    return '$name ist mit $_temp0 verknüpft. Die Touren bleiben erhalten, nur $name wird daraus entfernt.';
  }

  @override
  String profileDeletePartnerUnlinked(String name) {
    return '$name wird gelöscht.';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'English';

  @override
  String get goalLabel => 'Jahresziel';

  @override
  String goalValue(int count) {
    return '$count Gipfel';
  }

  @override
  String get goalNone => 'Kein Ziel';

  @override
  String get goalDialogLabel => 'Gipfel pro Jahr';

  @override
  String get goalInvalid => 'Bitte eine Zahl von 1 bis 999 eingeben.';

  @override
  String get saveAction => 'Speichern';

  @override
  String get removeAction => 'Entfernen';

  @override
  String get backupAction => 'Backup & Export (JSON/CSV)';

  @override
  String get aboutTitle => 'Datenquelle und Lizenzen';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDataSource =>
      'Alle Wege in dieser Version sind erfundene Beispieldaten. Echte Wegedaten folgen, sobald der Sächsische Bergsteigerbund zustimmt.';

  @override
  String get aboutOffline =>
      'Alle Daten bleiben auf diesem Gerät. Die App sendet nichts.';

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get aboutSourceCode => 'Quellcode auf GitHub';

  @override
  String get feedbackIntro => 'Hilf mit, die App besser zu machen.';

  @override
  String get feedbackCategoryLabel => 'Worum geht es?';

  @override
  String get feedbackIdea => 'Idee';

  @override
  String get feedbackBug => 'Fehler';

  @override
  String get feedbackPraise => 'Lob';

  @override
  String get feedbackOther => 'Sonstiges';

  @override
  String get feedbackMessageLabel => 'Deine Nachricht';

  @override
  String get feedbackMessageHint => 'Was gefällt dir, was fehlt, was nervt?';

  @override
  String get feedbackMessageRequired => 'Bitte schreib eine Nachricht.';

  @override
  String get feedbackRatingLabel => 'Wie gefällt dir die App?';

  @override
  String feedbackRatingStar(int count) {
    return '$count von 5 Sternen';
  }

  @override
  String get feedbackDeviceInfo => 'Geräteinfos anhängen';

  @override
  String get feedbackDeviceInfoHint =>
      'App-Version und Betriebssystem · standardmäßig aus';

  @override
  String get feedbackSendMail => 'E-Mail-Entwurf öffnen';

  @override
  String get feedbackCopy => 'Text kopieren';

  @override
  String get feedbackCopied =>
      'Feedback-Text kopiert. Du kannst ihn jetzt in eine E-Mail einfügen.';

  @override
  String get feedbackMailFallback =>
      'Keine E-Mail-App gefunden. Der Text wurde kopiert.';

  @override
  String feedbackSubject(String category) {
    return 'Sandsteinbuch-Feedback: $category';
  }

  @override
  String feedbackBodyRating(int count) {
    return 'Bewertung: $count/5';
  }

  @override
  String feedbackBodyDevice(String info) {
    return 'Gerät: $info';
  }

  @override
  String get backupTitle => 'Backup & Export';

  @override
  String get backupIntro =>
      'Deine Daten gehören dir. Sichere sie als Datei oder übertrage sie auf ein anderes Gerät.';

  @override
  String get backupExportJson => 'Komplettes Backup (JSON)';

  @override
  String get backupExportJsonHint =>
      'Alle Touren, Wege, Partner und die Merkliste';

  @override
  String get backupExportCsv => 'Touren als Tabelle (CSV)';

  @override
  String get backupExportCsvHint => 'Zum Öffnen in Excel oder Numbers';

  @override
  String get backupSave => 'Speichern';

  @override
  String get backupShare => 'Teilen';

  @override
  String get backupImport => 'Backup importieren';

  @override
  String get backupImportHint =>
      'Vorhandene Daten bleiben erhalten, doppelte Touren werden übersprungen.';

  @override
  String get backupPreviewTitle => 'Import prüfen';

  @override
  String backupPreviewBody(
    int routes,
    int partners,
    int tours,
    int duplicates,
  ) {
    return '$routes neue Wege, $partners neue Partner, $tours neue Touren. $duplicates Touren sind schon vorhanden.';
  }

  @override
  String get backupImportAction => 'Importieren';

  @override
  String get backupNothingNew => 'Diese Datei enthält nichts Neues.';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Touren importiert.',
      one: '1 Tour importiert.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaved => 'Datei gespeichert.';

  @override
  String backupError(String reason) {
    return 'Die Datei wurde nicht importiert: $reason';
  }

  @override
  String get backupErrorNotJson => 'keine gültige JSON-Datei.';

  @override
  String get backupErrorWrongFormat => 'kein Sandsteinbuch-Backup.';

  @override
  String get backupErrorVersion =>
      'diese Backup-Version wird nicht unterstützt.';

  @override
  String get backupErrorField => 'ungültige oder fehlende Angaben.';

  @override
  String get backupErrorReference =>
      'die Verweise in der Datei passen nicht zusammen.';

  @override
  String get backupFailed => 'Aktion fehlgeschlagen. Es wurde nichts geändert.';

  @override
  String get privacyTitle => 'Datenschutz';

  @override
  String get privacyLocalTitle => 'Alles bleibt auf deinem Gerät';

  @override
  String get privacyLocal =>
      'Touren, Partner, Merkliste, Fotos und Einstellungen speichert Sandsteinbuch nur lokal auf diesem Gerät.';

  @override
  String get privacyNoAccountTitle => 'Kein Konto, kein Tracking';

  @override
  String get privacyNoAccount =>
      'Es gibt keine Anmeldung, keine Werbung und keine Analyse- oder Absturzdienste.';

  @override
  String get privacyNetworkTitle => 'Keine Verbindung ins Internet';

  @override
  String get privacyNetwork =>
      'Die App baut selbst keine Internetverbindung auf. Nur wenn du Feedback sendest oder eine Datei teilst, übergibt sie Daten an die App, die du dafür auswählst.';

  @override
  String get privacyDeleteTitle => 'Löschen und sichern';

  @override
  String get privacyDelete =>
      'Wenn du die App löschst, sind alle Daten weg. Sichere sie vorher unter Backup & Export.';

  @override
  String get legalNoticeTitle => 'Impressum';

  @override
  String get legalNoticeProviderTitle => 'Angaben gemäß § 5 DDG';

  @override
  String get legalNoticeContactTitle => 'Kontakt';

  @override
  String get legalNoticeEmailLabel => 'E-Mail';

  @override
  String get legalNoticeResponsibleTitle =>
      'Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV';

  @override
  String get tourPhotoLabel => 'Foto';

  @override
  String get tourPhotoCamera => 'Foto aufnehmen';

  @override
  String get tourPhotoGallery => 'Aus Galerie wählen';

  @override
  String get tourPhotoRemove => 'Foto entfernen';

  @override
  String get tourPhotoTooLarge => 'Das Foto ist zu groß (höchstens 15 MB).';

  @override
  String get tourPhotoError => 'Das Foto konnte nicht geladen werden.';

  @override
  String get aboutSourcesTitle => 'Datenquellen';

  @override
  String get aboutNoSources =>
      'Noch keine echten Wegedaten importiert. Alle Wege sind erfundene Beispiele.';

  @override
  String aboutSource(String name, String version, String license) {
    return '$name · Stand $version · Lizenz: $license';
  }

  @override
  String get debugImportRoutes => 'Wege importieren (nur Entwicklung)';

  @override
  String routeImportDone(
    int inserted,
    int updated,
    int deleted,
    int unchanged,
  ) {
    return '$inserted neu, $updated geändert, $deleted gelöscht, $unchanged unverändert.';
  }

  @override
  String routeImportFailed(int count, int line, String message) {
    return 'Import abgebrochen, nichts geändert. $count Fehler, zuerst Zeile $line: $message';
  }

  @override
  String get startStatLead => 'Vorstieg';

  @override
  String startActionWatchlist(int count) {
    return 'Merkliste ($count)';
  }

  @override
  String startRingSemantics(int done, int goal) {
    return 'Jahresziel: $done von $goal Gipfeln';
  }

  @override
  String get startRingSummits => 'Gipfel';

  @override
  String get startLatestTours => 'Letzte Touren';

  @override
  String get startCalendarTitle => 'Kletter-Tage';

  @override
  String startCalendarSemantics(int weeks, int days, int tours) {
    return 'Letzte $weeks Wochen: $days Kletter-Tage, $tours Touren';
  }

  @override
  String startAnniversaryTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Heute vor $years Jahren',
      one: 'Heute vor einem Jahr',
    );
    return '$_temp0';
  }

  @override
  String startHardestLeadTitle(String year) {
    return 'Schwerster Vorstieg $year';
  }

  @override
  String startAreasTitle(String year) {
    return 'Gebiete $year';
  }

  @override
  String startAreaLine(int tours, int summits) {
    String _temp0 = intl.Intl.pluralLogic(
      tours,
      locale: localeName,
      other: '$tours Touren',
      one: '1 Tour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      summits,
      locale: localeName,
      other: '$summits Gipfel',
      one: '1 Gipfel',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get startMilestoneTitle => 'Meilenstein';

  @override
  String startMilestoneReached(int count) {
    return '$count Gipfel erreicht';
  }

  @override
  String startMilestoneNext(int left, int next) {
    return 'Noch $left bis $next Gipfel';
  }

  @override
  String get startChecklistTitle => 'Los geht\'s';

  @override
  String get startChecklistName => 'Namen setzen';

  @override
  String get startChecklistGoal => 'Jahresziel setzen';

  @override
  String get startChecklistTour => 'Erste Tour eintragen';

  @override
  String get startChecklistDone => 'erledigt';
}
