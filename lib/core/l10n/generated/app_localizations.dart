import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Sandsteinbuch'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginTitle;

  /// No description provided for @startTitle.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get startTitle;

  /// No description provided for @routeSearchTitle.
  ///
  /// In de, this message translates to:
  /// **'Wegesuche'**
  String get routeSearchTitle;

  /// No description provided for @routeDetailTitle.
  ///
  /// In de, this message translates to:
  /// **'Wegedetail'**
  String get routeDetailTitle;

  /// No description provided for @tourCreateTitle.
  ///
  /// In de, this message translates to:
  /// **'Tour eintragen'**
  String get tourCreateTitle;

  /// No description provided for @tourBookTitle.
  ///
  /// In de, this message translates to:
  /// **'Tourenbuch'**
  String get tourBookTitle;

  /// No description provided for @tourBookEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Touren eingetragen.'**
  String get tourBookEmpty;

  /// No description provided for @tourBookNoFilterResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Touren entsprechen den Filtern.'**
  String get tourBookNoFilterResults;

  /// No description provided for @tourBookClearFiltersAction.
  ///
  /// In de, this message translates to:
  /// **'Filter zurücksetzen'**
  String get tourBookClearFiltersAction;

  /// No description provided for @tourBookLoadError.
  ///
  /// In de, this message translates to:
  /// **'Touren konnten nicht geladen werden.'**
  String get tourBookLoadError;

  /// No description provided for @tourBookNoPartners.
  ///
  /// In de, this message translates to:
  /// **'Keine Partner'**
  String get tourBookNoPartners;

  /// No description provided for @tourBookCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tour} other{{count} Touren}}'**
  String tourBookCount(int count);

  /// No description provided for @tourBookCountInYear.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tour} other{{count} Touren}} in {year}'**
  String tourBookCountInYear(int count, String year);

  /// No description provided for @tourYearFilterLabel.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get tourYearFilterLabel;

  /// No description provided for @tourAllYears.
  ///
  /// In de, this message translates to:
  /// **'Alle Jahre'**
  String get tourAllYears;

  /// No description provided for @tourStyleFilterLabel.
  ///
  /// In de, this message translates to:
  /// **'Stil'**
  String get tourStyleFilterLabel;

  /// No description provided for @tourAllStyles.
  ///
  /// In de, this message translates to:
  /// **'Alle Stile'**
  String get tourAllStyles;

  /// No description provided for @tourEditTitle.
  ///
  /// In de, this message translates to:
  /// **'Tour bearbeiten'**
  String get tourEditTitle;

  /// No description provided for @tourEditAction.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get tourEditAction;

  /// No description provided for @tourUpdateAction.
  ///
  /// In de, this message translates to:
  /// **'Änderungen speichern'**
  String get tourUpdateAction;

  /// No description provided for @tourUpdateError.
  ///
  /// In de, this message translates to:
  /// **'Die Tour konnte nicht aktualisiert werden.'**
  String get tourUpdateError;

  /// No description provided for @tourDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Tour löschen?'**
  String get tourDeleteTitle;

  /// No description provided for @tourDeleteConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du diese Tour wirklich löschen?'**
  String get tourDeleteConfirmation;

  /// No description provided for @tourDeleteAction.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get tourDeleteAction;

  /// No description provided for @tourDeleteError.
  ///
  /// In de, this message translates to:
  /// **'Die Tour konnte nicht gelöscht werden.'**
  String get tourDeleteError;

  /// No description provided for @tourNotFound.
  ///
  /// In de, this message translates to:
  /// **'Diese Tour wurde nicht gefunden.'**
  String get tourNotFound;

  /// No description provided for @statisticsTitle.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get statisticsTitle;

  /// No description provided for @profileTitle.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @feedbackTitle.
  ///
  /// In de, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @navStart.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get navStart;

  /// No description provided for @navSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche'**
  String get navSearch;

  /// No description provided for @navTours.
  ///
  /// In de, this message translates to:
  /// **'Touren'**
  String get navTours;

  /// No description provided for @navStatistics.
  ///
  /// In de, this message translates to:
  /// **'Statistik'**
  String get navStatistics;

  /// No description provided for @navProfile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @placeholderMessage.
  ///
  /// In de, this message translates to:
  /// **'Platzhalter – hier entsteht später die Funktion.'**
  String get placeholderMessage;

  /// No description provided for @tourCreateAction.
  ///
  /// In de, this message translates to:
  /// **'Tour eintragen'**
  String get tourCreateAction;

  /// No description provided for @tourSelectRoute.
  ///
  /// In de, this message translates to:
  /// **'Weg auswählen'**
  String get tourSelectRoute;

  /// No description provided for @tourRouteLabel.
  ///
  /// In de, this message translates to:
  /// **'Weg'**
  String get tourRouteLabel;

  /// No description provided for @tourDateLabel.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get tourDateLabel;

  /// No description provided for @tourSelectDate.
  ///
  /// In de, this message translates to:
  /// **'Datum auswählen'**
  String get tourSelectDate;

  /// No description provided for @tourStyleLabel.
  ///
  /// In de, this message translates to:
  /// **'Stil'**
  String get tourStyleLabel;

  /// No description provided for @tourStyleVorstieg.
  ///
  /// In de, this message translates to:
  /// **'Vorstieg'**
  String get tourStyleVorstieg;

  /// No description provided for @tourStyleNachstieg.
  ///
  /// In de, this message translates to:
  /// **'Nachstieg'**
  String get tourStyleNachstieg;

  /// No description provided for @tourStyleRotpunkt.
  ///
  /// In de, this message translates to:
  /// **'Rotpunkt'**
  String get tourStyleRotpunkt;

  /// No description provided for @tourStyleAlleingang.
  ///
  /// In de, this message translates to:
  /// **'Alleingang'**
  String get tourStyleAlleingang;

  /// No description provided for @tourPartnersLabel.
  ///
  /// In de, this message translates to:
  /// **'Partner'**
  String get tourPartnersLabel;

  /// No description provided for @tourAddPartnerAction.
  ///
  /// In de, this message translates to:
  /// **'Partner hinzufügen'**
  String get tourAddPartnerAction;

  /// No description provided for @tourPartnerNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get tourPartnerNameLabel;

  /// No description provided for @tourPartnerAddError.
  ///
  /// In de, this message translates to:
  /// **'Der Partner konnte nicht gespeichert werden.'**
  String get tourPartnerAddError;

  /// No description provided for @tourPartnersLoadError.
  ///
  /// In de, this message translates to:
  /// **'Partner konnten nicht geladen werden.'**
  String get tourPartnersLoadError;

  /// No description provided for @tourCancelAction.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get tourCancelAction;

  /// No description provided for @tourNotesLabel.
  ///
  /// In de, this message translates to:
  /// **'Notiz (optional)'**
  String get tourNotesLabel;

  /// No description provided for @tourSaveAction.
  ///
  /// In de, this message translates to:
  /// **'Tour speichern'**
  String get tourSaveAction;

  /// No description provided for @tourRouteRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte wähle einen Weg aus.'**
  String get tourRouteRequired;

  /// No description provided for @tourDateRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte wähle ein Datum aus.'**
  String get tourDateRequired;

  /// No description provided for @tourDateFutureError.
  ///
  /// In de, this message translates to:
  /// **'Das Datum darf nicht in der Zukunft liegen.'**
  String get tourDateFutureError;

  /// No description provided for @tourSaveError.
  ///
  /// In de, this message translates to:
  /// **'Die Tour konnte nicht gespeichert werden. Bitte versuche es erneut.'**
  String get tourSaveError;

  /// No description provided for @tourRoutesLoadError.
  ///
  /// In de, this message translates to:
  /// **'Wege konnten nicht geladen werden.'**
  String get tourRoutesLoadError;

  /// No description provided for @tourNoRoutesAvailable.
  ///
  /// In de, this message translates to:
  /// **'Es sind keine Wege verfügbar.'**
  String get tourNoRoutesAvailable;

  /// No description provided for @retryAction.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retryAction;

  /// No description provided for @feedbackAction.
  ///
  /// In de, this message translates to:
  /// **'Feedback'**
  String get feedbackAction;

  /// No description provided for @loginAction.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginAction;

  /// No description provided for @returnToAppAction.
  ///
  /// In de, this message translates to:
  /// **'Zur App zurück'**
  String get returnToAppAction;

  /// No description provided for @appearanceTitle.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get appearanceTitle;

  /// No description provided for @themeModeLabel.
  ///
  /// In de, this message translates to:
  /// **'Farbschema'**
  String get themeModeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get themeDark;

  /// No description provided for @appLogoTitle.
  ///
  /// In de, this message translates to:
  /// **'App-Logo'**
  String get appLogoTitle;

  /// No description provided for @logoPaletteWald.
  ///
  /// In de, this message translates to:
  /// **'Wald'**
  String get logoPaletteWald;

  /// No description provided for @logoPaletteElbe.
  ///
  /// In de, this message translates to:
  /// **'Elbnebel'**
  String get logoPaletteElbe;

  /// No description provided for @logoPaletteSand.
  ///
  /// In de, this message translates to:
  /// **'Sandstein'**
  String get logoPaletteSand;

  /// No description provided for @logoPaletteAbend.
  ///
  /// In de, this message translates to:
  /// **'Abendglühen'**
  String get logoPaletteAbend;

  /// No description provided for @logoPaletteMoos.
  ///
  /// In de, this message translates to:
  /// **'Moos'**
  String get logoPaletteMoos;

  /// No description provided for @logoPaletteNacht.
  ///
  /// In de, this message translates to:
  /// **'Gipfelnacht'**
  String get logoPaletteNacht;

  /// No description provided for @logoPaletteBeere.
  ///
  /// In de, this message translates to:
  /// **'Heidelbeere'**
  String get logoPaletteBeere;

  /// No description provided for @logoPaletteGranit.
  ///
  /// In de, this message translates to:
  /// **'Granit'**
  String get logoPaletteGranit;

  /// No description provided for @statsOverview.
  ///
  /// In de, this message translates to:
  /// **'Übersicht'**
  String get statsOverview;

  /// No description provided for @statsGrades.
  ///
  /// In de, this message translates to:
  /// **'Grade'**
  String get statsGrades;

  /// No description provided for @statsAreas.
  ///
  /// In de, this message translates to:
  /// **'Gebiete'**
  String get statsAreas;

  /// No description provided for @statsPartners.
  ///
  /// In de, this message translates to:
  /// **'Partner'**
  String get statsPartners;

  /// No description provided for @startSeason.
  ///
  /// In de, this message translates to:
  /// **'Saison {year}'**
  String startSeason(String year);

  /// No description provided for @startStatTours.
  ///
  /// In de, this message translates to:
  /// **'Touren'**
  String get startStatTours;

  /// No description provided for @startStatSummits.
  ///
  /// In de, this message translates to:
  /// **'Gipfel'**
  String get startStatSummits;

  /// No description provided for @startLatestTour.
  ///
  /// In de, this message translates to:
  /// **'Letzte Tour'**
  String get startLatestTour;

  /// No description provided for @startNewSummits.
  ///
  /// In de, this message translates to:
  /// **'Neue Gipfel {year}'**
  String startNewSummits(String year);

  /// No description provided for @startNoNewSummits.
  ///
  /// In de, this message translates to:
  /// **'Noch keine neuen Gipfel in diesem Jahr.'**
  String get startNoNewSummits;

  /// No description provided for @startEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Touren. Trag deine erste Tour ein.'**
  String get startEmpty;

  /// No description provided for @startLoadError.
  ///
  /// In de, this message translates to:
  /// **'Die Übersicht konnte nicht geladen werden.'**
  String get startLoadError;

  /// No description provided for @routeSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Gipfel oder Weg suchen'**
  String get routeSearchHint;

  /// No description provided for @routeAreaFilterLabel.
  ///
  /// In de, this message translates to:
  /// **'Gebiet'**
  String get routeAreaFilterLabel;

  /// No description provided for @routeAllAreas.
  ///
  /// In de, this message translates to:
  /// **'Alle Gebiete'**
  String get routeAllAreas;

  /// No description provided for @routeSortName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get routeSortName;

  /// No description provided for @routeSortGrade.
  ///
  /// In de, this message translates to:
  /// **'Grad'**
  String get routeSortGrade;

  /// No description provided for @routeSearchNoResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Wege gefunden.'**
  String get routeSearchNoResults;

  /// No description provided for @routeSampleBadge.
  ///
  /// In de, this message translates to:
  /// **'Beispiel'**
  String get routeSampleBadge;

  /// No description provided for @routeGradeLabel.
  ///
  /// In de, this message translates to:
  /// **'Grad'**
  String get routeGradeLabel;

  /// No description provided for @routeDescriptionLabel.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get routeDescriptionLabel;

  /// No description provided for @routeTopoPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Topo folgt später.'**
  String get routeTopoPlaceholder;

  /// No description provided for @routeAscents.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Noch keine eigene Begehung} =1{1 eigene Begehung} other{{count} eigene Begehungen}}'**
  String routeAscents(int count);

  /// No description provided for @routeOwnToursTitle.
  ///
  /// In de, this message translates to:
  /// **'Meine Begehungen'**
  String get routeOwnToursTitle;

  /// No description provided for @routeNotFound.
  ///
  /// In de, this message translates to:
  /// **'Dieser Weg wurde nicht gefunden.'**
  String get routeNotFound;

  /// No description provided for @routeGradeAll.
  ///
  /// In de, this message translates to:
  /// **'Alle Grade'**
  String get routeGradeAll;

  /// No description provided for @routeGradeRange.
  ///
  /// In de, this message translates to:
  /// **'Grad {from}–{to}'**
  String routeGradeRange(String from, String to);

  /// No description provided for @routeSortChip.
  ///
  /// In de, this message translates to:
  /// **'Sortieren: {sort}'**
  String routeSortChip(String sort);

  /// No description provided for @routeNotClimbedFilter.
  ///
  /// In de, this message translates to:
  /// **'Nicht geklettert'**
  String get routeNotClimbedFilter;

  /// No description provided for @routeWatchlistFilter.
  ///
  /// In de, this message translates to:
  /// **'Merkliste'**
  String get routeWatchlistFilter;

  /// No description provided for @routeClimbedCount.
  ///
  /// In de, this message translates to:
  /// **'{count}× geklettert'**
  String routeClimbedCount(int count);

  /// No description provided for @routeWatchlistAdd.
  ///
  /// In de, this message translates to:
  /// **'Auf die Merkliste'**
  String get routeWatchlistAdd;

  /// No description provided for @routeWatchlistRemove.
  ///
  /// In de, this message translates to:
  /// **'Von der Merkliste nehmen'**
  String get routeWatchlistRemove;

  /// No description provided for @routeSampleFooter.
  ///
  /// In de, this message translates to:
  /// **'Beispieldaten · offline · echte Wegedaten folgen (SBB)'**
  String get routeSampleFooter;

  /// No description provided for @routeGradeSheetTitle.
  ///
  /// In de, this message translates to:
  /// **'Grad-Bereich'**
  String get routeGradeSheetTitle;

  /// No description provided for @doneAction.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get doneAction;

  /// No description provided for @routeLogTourAction.
  ///
  /// In de, this message translates to:
  /// **'Tour auf diesem Weg eintragen'**
  String get routeLogTourAction;

  /// No description provided for @routeClimbedTile.
  ///
  /// In de, this message translates to:
  /// **'geklettert'**
  String get routeClimbedTile;

  /// No description provided for @statsAllYears.
  ///
  /// In de, this message translates to:
  /// **'Gesamt'**
  String get statsAllYears;

  /// No description provided for @statsYearLabel.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum'**
  String get statsYearLabel;

  /// No description provided for @statsAllTime.
  ///
  /// In de, this message translates to:
  /// **'Alle Jahre'**
  String get statsAllTime;

  /// No description provided for @statsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Touren im gewählten Zeitraum.'**
  String get statsEmpty;

  /// No description provided for @statsHardestLead.
  ///
  /// In de, this message translates to:
  /// **'schwerster Vorstieg'**
  String get statsHardestLead;

  /// No description provided for @statsLeadShare.
  ///
  /// In de, this message translates to:
  /// **'Vorstieg'**
  String get statsLeadShare;

  /// No description provided for @statsMostFrequentGrade.
  ///
  /// In de, this message translates to:
  /// **'häufigster Grad'**
  String get statsMostFrequentGrade;

  /// No description provided for @statsToursPerMonth.
  ///
  /// In de, this message translates to:
  /// **'Touren pro Monat'**
  String get statsToursPerMonth;

  /// No description provided for @statsGradePyramid.
  ///
  /// In de, this message translates to:
  /// **'Grad-Pyramide (Vorstieg)'**
  String get statsGradePyramid;

  /// No description provided for @statsGradeDistribution.
  ///
  /// In de, this message translates to:
  /// **'Verteilung aller Touren'**
  String get statsGradeDistribution;

  /// No description provided for @statsHardestLeadPerYear.
  ///
  /// In de, this message translates to:
  /// **'Höchster Vorstieg pro Jahr'**
  String get statsHardestLeadPerYear;

  /// No description provided for @statsInvalidGrades.
  ///
  /// In de, this message translates to:
  /// **'{count} Touren ohne gültigen Grad'**
  String statsInvalidGrades(int count);

  /// No description provided for @statsTopPartner.
  ///
  /// In de, this message translates to:
  /// **'Häufigster Partner'**
  String get statsTopPartner;

  /// No description provided for @statsToursCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tour} other{{count} Touren}}'**
  String statsToursCount(int count);

  /// No description provided for @statsSummitsCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Gipfel} other{{count} Gipfel}}'**
  String statsSummitsCount(int count);

  /// No description provided for @statsPartnerRanking.
  ///
  /// In de, this message translates to:
  /// **'Partner-Rangliste'**
  String get statsPartnerRanking;

  /// No description provided for @statsWeekdays.
  ///
  /// In de, this message translates to:
  /// **'Wochentage'**
  String get statsWeekdays;

  /// No description provided for @statsStyles.
  ///
  /// In de, this message translates to:
  /// **'Stile'**
  String get statsStyles;

  /// No description provided for @statsNoPartners.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Touren mit Partnern.'**
  String get statsNoPartners;

  /// No description provided for @statsNone.
  ///
  /// In de, this message translates to:
  /// **'–'**
  String get statsNone;

  /// No description provided for @startWelcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen zurück'**
  String get startWelcome;

  /// No description provided for @startHello.
  ///
  /// In de, this message translates to:
  /// **'Hallo, {name}'**
  String startHello(String name);

  /// No description provided for @startHelloAnonymous.
  ///
  /// In de, this message translates to:
  /// **'Hallo!'**
  String get startHelloAnonymous;

  /// No description provided for @startGoalTitle.
  ///
  /// In de, this message translates to:
  /// **'Jahresziel'**
  String get startGoalTitle;

  /// No description provided for @startGoalProgress.
  ///
  /// In de, this message translates to:
  /// **'{done} von {goal} Gipfeln'**
  String startGoalProgress(int done, int goal);

  /// No description provided for @startGoalReached.
  ///
  /// In de, this message translates to:
  /// **'Ziel erreicht!'**
  String get startGoalReached;

  /// No description provided for @startGoalNotSet.
  ///
  /// In de, this message translates to:
  /// **'Setze dir ein Jahresziel: wie viele Gipfel willst du dieses Jahr besteigen?'**
  String get startGoalNotSet;

  /// No description provided for @startGoalSetAction.
  ///
  /// In de, this message translates to:
  /// **'Ziel setzen'**
  String get startGoalSetAction;

  /// No description provided for @startRepeatAction.
  ///
  /// In de, this message translates to:
  /// **'Nochmal'**
  String get startRepeatAction;

  /// No description provided for @startRepeatDone.
  ///
  /// In de, this message translates to:
  /// **'Tour mit heutigem Datum eingetragen.'**
  String get startRepeatDone;

  /// No description provided for @profileLocalHint.
  ///
  /// In de, this message translates to:
  /// **'Lokales Profil, kein Konto'**
  String get profileLocalHint;

  /// No description provided for @profileNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get profileNameLabel;

  /// No description provided for @profileNamePlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Dein Name'**
  String get profileNamePlaceholder;

  /// No description provided for @profileEditName.
  ///
  /// In de, this message translates to:
  /// **'Namen ändern'**
  String get profileEditName;

  /// No description provided for @profilePartnersTitle.
  ///
  /// In de, this message translates to:
  /// **'Kletterpartner'**
  String get profilePartnersTitle;

  /// No description provided for @profileNoPartners.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Partner.'**
  String get profileNoPartners;

  /// No description provided for @profileRenameAction.
  ///
  /// In de, this message translates to:
  /// **'Umbenennen'**
  String get profileRenameAction;

  /// No description provided for @profileRenameTitle.
  ///
  /// In de, this message translates to:
  /// **'Partner umbenennen'**
  String get profileRenameTitle;

  /// No description provided for @profileDeletePartnerTitle.
  ///
  /// In de, this message translates to:
  /// **'Partner löschen?'**
  String get profileDeletePartnerTitle;

  /// No description provided for @profileDeletePartnerLinked.
  ///
  /// In de, this message translates to:
  /// **'{name} ist mit {count, plural, =1{1 Tour} other{{count} Touren}} verknüpft. Die Touren bleiben erhalten, nur {name} wird daraus entfernt.'**
  String profileDeletePartnerLinked(String name, int count);

  /// No description provided for @profileDeletePartnerUnlinked.
  ///
  /// In de, this message translates to:
  /// **'{name} wird gelöscht.'**
  String profileDeletePartnerUnlinked(String name);

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageGerman.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageEnglish.
  ///
  /// In de, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @goalLabel.
  ///
  /// In de, this message translates to:
  /// **'Jahresziel'**
  String get goalLabel;

  /// No description provided for @goalValue.
  ///
  /// In de, this message translates to:
  /// **'{count} Gipfel'**
  String goalValue(int count);

  /// No description provided for @goalNone.
  ///
  /// In de, this message translates to:
  /// **'Kein Ziel'**
  String get goalNone;

  /// No description provided for @goalDialogLabel.
  ///
  /// In de, this message translates to:
  /// **'Gipfel pro Jahr'**
  String get goalDialogLabel;

  /// No description provided for @goalInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Zahl von 1 bis 999 eingeben.'**
  String get goalInvalid;

  /// No description provided for @saveAction.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get saveAction;

  /// No description provided for @removeAction.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get removeAction;

  /// No description provided for @backupAction.
  ///
  /// In de, this message translates to:
  /// **'Backup & Export (JSON/CSV)'**
  String get backupAction;

  /// No description provided for @aboutTitle.
  ///
  /// In de, this message translates to:
  /// **'Datenquelle und Lizenzen'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDataSource.
  ///
  /// In de, this message translates to:
  /// **'Alle Wege in dieser Version sind erfundene Beispieldaten. Echte Wegedaten folgen, sobald der Sächsische Bergsteigerbund zustimmt.'**
  String get aboutDataSource;

  /// No description provided for @aboutOffline.
  ///
  /// In de, this message translates to:
  /// **'Alle Daten bleiben auf diesem Gerät. Die App sendet nichts.'**
  String get aboutOffline;

  /// No description provided for @aboutLicenses.
  ///
  /// In de, this message translates to:
  /// **'Open-Source-Lizenzen'**
  String get aboutLicenses;

  /// No description provided for @aboutSourceCode.
  ///
  /// In de, this message translates to:
  /// **'Quellcode auf GitHub'**
  String get aboutSourceCode;

  /// No description provided for @feedbackIntro.
  ///
  /// In de, this message translates to:
  /// **'Hilf mit, die App besser zu machen.'**
  String get feedbackIntro;

  /// No description provided for @feedbackCategoryLabel.
  ///
  /// In de, this message translates to:
  /// **'Worum geht es?'**
  String get feedbackCategoryLabel;

  /// No description provided for @feedbackIdea.
  ///
  /// In de, this message translates to:
  /// **'Idee'**
  String get feedbackIdea;

  /// No description provided for @feedbackBug.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get feedbackBug;

  /// No description provided for @feedbackPraise.
  ///
  /// In de, this message translates to:
  /// **'Lob'**
  String get feedbackPraise;

  /// No description provided for @feedbackOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get feedbackOther;

  /// No description provided for @feedbackMessageLabel.
  ///
  /// In de, this message translates to:
  /// **'Deine Nachricht'**
  String get feedbackMessageLabel;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In de, this message translates to:
  /// **'Was gefällt dir, was fehlt, was nervt?'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackMessageRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte schreib eine Nachricht.'**
  String get feedbackMessageRequired;

  /// No description provided for @feedbackRatingLabel.
  ///
  /// In de, this message translates to:
  /// **'Wie gefällt dir die App?'**
  String get feedbackRatingLabel;

  /// No description provided for @feedbackRatingStar.
  ///
  /// In de, this message translates to:
  /// **'{count} von 5 Sternen'**
  String feedbackRatingStar(int count);

  /// No description provided for @feedbackDeviceInfo.
  ///
  /// In de, this message translates to:
  /// **'Geräteinfos anhängen'**
  String get feedbackDeviceInfo;

  /// No description provided for @feedbackDeviceInfoHint.
  ///
  /// In de, this message translates to:
  /// **'App-Version und Betriebssystem · standardmäßig aus'**
  String get feedbackDeviceInfoHint;

  /// No description provided for @feedbackSendMail.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Entwurf öffnen'**
  String get feedbackSendMail;

  /// No description provided for @feedbackCopy.
  ///
  /// In de, this message translates to:
  /// **'Text kopieren'**
  String get feedbackCopy;

  /// No description provided for @feedbackCopied.
  ///
  /// In de, this message translates to:
  /// **'Feedback-Text kopiert. Du kannst ihn jetzt in eine E-Mail einfügen.'**
  String get feedbackCopied;

  /// No description provided for @feedbackMailFallback.
  ///
  /// In de, this message translates to:
  /// **'Keine E-Mail-App gefunden. Der Text wurde kopiert.'**
  String get feedbackMailFallback;

  /// No description provided for @feedbackSubject.
  ///
  /// In de, this message translates to:
  /// **'Sandsteinbuch-Feedback: {category}'**
  String feedbackSubject(String category);

  /// No description provided for @feedbackBodyRating.
  ///
  /// In de, this message translates to:
  /// **'Bewertung: {count}/5'**
  String feedbackBodyRating(int count);

  /// No description provided for @feedbackBodyDevice.
  ///
  /// In de, this message translates to:
  /// **'Gerät: {info}'**
  String feedbackBodyDevice(String info);

  /// No description provided for @backupTitle.
  ///
  /// In de, this message translates to:
  /// **'Backup & Export'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In de, this message translates to:
  /// **'Deine Daten gehören dir. Sichere sie als Datei oder übertrage sie auf ein anderes Gerät.'**
  String get backupIntro;

  /// No description provided for @backupExportJson.
  ///
  /// In de, this message translates to:
  /// **'Komplettes Backup (JSON)'**
  String get backupExportJson;

  /// No description provided for @backupExportJsonHint.
  ///
  /// In de, this message translates to:
  /// **'Alle Touren, Wege, Partner und die Merkliste'**
  String get backupExportJsonHint;

  /// No description provided for @backupExportCsv.
  ///
  /// In de, this message translates to:
  /// **'Touren als Tabelle (CSV)'**
  String get backupExportCsv;

  /// No description provided for @backupExportCsvHint.
  ///
  /// In de, this message translates to:
  /// **'Zum Öffnen in Excel oder Numbers'**
  String get backupExportCsvHint;

  /// No description provided for @backupSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get backupSave;

  /// No description provided for @backupShare.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get backupShare;

  /// No description provided for @backupImport.
  ///
  /// In de, this message translates to:
  /// **'Backup importieren'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In de, this message translates to:
  /// **'Vorhandene Daten bleiben erhalten, doppelte Touren werden übersprungen.'**
  String get backupImportHint;

  /// No description provided for @backupPreviewTitle.
  ///
  /// In de, this message translates to:
  /// **'Import prüfen'**
  String get backupPreviewTitle;

  /// No description provided for @backupPreviewBody.
  ///
  /// In de, this message translates to:
  /// **'{routes} neue Wege, {partners} neue Partner, {tours} neue Touren. {duplicates} Touren sind schon vorhanden.'**
  String backupPreviewBody(int routes, int partners, int tours, int duplicates);

  /// No description provided for @backupImportAction.
  ///
  /// In de, this message translates to:
  /// **'Importieren'**
  String get backupImportAction;

  /// No description provided for @backupNothingNew.
  ///
  /// In de, this message translates to:
  /// **'Diese Datei enthält nichts Neues.'**
  String get backupNothingNew;

  /// No description provided for @backupImported.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tour importiert.} other{{count} Touren importiert.}}'**
  String backupImported(int count);

  /// No description provided for @backupSaved.
  ///
  /// In de, this message translates to:
  /// **'Datei gespeichert.'**
  String get backupSaved;

  /// No description provided for @backupError.
  ///
  /// In de, this message translates to:
  /// **'Die Datei wurde nicht importiert: {reason}'**
  String backupError(String reason);

  /// No description provided for @backupErrorNotJson.
  ///
  /// In de, this message translates to:
  /// **'keine gültige JSON-Datei.'**
  String get backupErrorNotJson;

  /// No description provided for @backupErrorWrongFormat.
  ///
  /// In de, this message translates to:
  /// **'kein Sandsteinbuch-Backup.'**
  String get backupErrorWrongFormat;

  /// No description provided for @backupErrorVersion.
  ///
  /// In de, this message translates to:
  /// **'diese Backup-Version wird nicht unterstützt.'**
  String get backupErrorVersion;

  /// No description provided for @backupErrorField.
  ///
  /// In de, this message translates to:
  /// **'ungültige oder fehlende Angaben.'**
  String get backupErrorField;

  /// No description provided for @backupErrorReference.
  ///
  /// In de, this message translates to:
  /// **'die Verweise in der Datei passen nicht zusammen.'**
  String get backupErrorReference;

  /// No description provided for @backupFailed.
  ///
  /// In de, this message translates to:
  /// **'Aktion fehlgeschlagen. Es wurde nichts geändert.'**
  String get backupFailed;

  /// No description provided for @privacyTitle.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get privacyTitle;

  /// No description provided for @privacyLocalTitle.
  ///
  /// In de, this message translates to:
  /// **'Alles bleibt auf deinem Gerät'**
  String get privacyLocalTitle;

  /// No description provided for @privacyLocal.
  ///
  /// In de, this message translates to:
  /// **'Touren, Partner, Merkliste, Fotos und Einstellungen speichert Sandsteinbuch nur lokal auf diesem Gerät.'**
  String get privacyLocal;

  /// No description provided for @privacyNoAccountTitle.
  ///
  /// In de, this message translates to:
  /// **'Kein Konto, kein Tracking'**
  String get privacyNoAccountTitle;

  /// No description provided for @privacyNoAccount.
  ///
  /// In de, this message translates to:
  /// **'Es gibt keine Anmeldung, keine Werbung und keine Analyse- oder Absturzdienste.'**
  String get privacyNoAccount;

  /// No description provided for @privacyNetworkTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung ins Internet'**
  String get privacyNetworkTitle;

  /// No description provided for @privacyNetwork.
  ///
  /// In de, this message translates to:
  /// **'Die App baut selbst keine Internetverbindung auf. Nur wenn du Feedback sendest oder eine Datei teilst, übergibt sie Daten an die App, die du dafür auswählst.'**
  String get privacyNetwork;

  /// No description provided for @privacyDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Löschen und sichern'**
  String get privacyDeleteTitle;

  /// No description provided for @privacyDelete.
  ///
  /// In de, this message translates to:
  /// **'Wenn du die App löschst, sind alle Daten weg. Sichere sie vorher unter Backup & Export.'**
  String get privacyDelete;

  /// No description provided for @legalNoticeTitle.
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get legalNoticeTitle;

  /// No description provided for @legalNoticeProviderTitle.
  ///
  /// In de, this message translates to:
  /// **'Angaben gemäß § 5 DDG'**
  String get legalNoticeProviderTitle;

  /// No description provided for @legalNoticeContactTitle.
  ///
  /// In de, this message translates to:
  /// **'Kontakt'**
  String get legalNoticeContactTitle;

  /// No description provided for @legalNoticeEmailLabel.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get legalNoticeEmailLabel;

  /// No description provided for @legalNoticeResponsibleTitle.
  ///
  /// In de, this message translates to:
  /// **'Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV'**
  String get legalNoticeResponsibleTitle;

  /// No description provided for @tourPhotoLabel.
  ///
  /// In de, this message translates to:
  /// **'Foto'**
  String get tourPhotoLabel;

  /// No description provided for @tourPhotoCamera.
  ///
  /// In de, this message translates to:
  /// **'Foto aufnehmen'**
  String get tourPhotoCamera;

  /// No description provided for @tourPhotoGallery.
  ///
  /// In de, this message translates to:
  /// **'Aus Galerie wählen'**
  String get tourPhotoGallery;

  /// No description provided for @tourPhotoRemove.
  ///
  /// In de, this message translates to:
  /// **'Foto entfernen'**
  String get tourPhotoRemove;

  /// No description provided for @tourPhotoTooLarge.
  ///
  /// In de, this message translates to:
  /// **'Das Foto ist zu groß (höchstens 15 MB).'**
  String get tourPhotoTooLarge;

  /// No description provided for @tourPhotoError.
  ///
  /// In de, this message translates to:
  /// **'Das Foto konnte nicht geladen werden.'**
  String get tourPhotoError;

  /// No description provided for @aboutSourcesTitle.
  ///
  /// In de, this message translates to:
  /// **'Datenquellen'**
  String get aboutSourcesTitle;

  /// No description provided for @aboutNoSources.
  ///
  /// In de, this message translates to:
  /// **'Noch keine echten Wegedaten importiert. Alle Wege sind erfundene Beispiele.'**
  String get aboutNoSources;

  /// No description provided for @aboutSource.
  ///
  /// In de, this message translates to:
  /// **'{name} · Stand {version} · Lizenz: {license}'**
  String aboutSource(String name, String version, String license);

  /// No description provided for @debugImportRoutes.
  ///
  /// In de, this message translates to:
  /// **'Wege importieren (nur Entwicklung)'**
  String get debugImportRoutes;

  /// No description provided for @routeImportDone.
  ///
  /// In de, this message translates to:
  /// **'{inserted} neu, {updated} geändert, {deleted} gelöscht, {unchanged} unverändert.'**
  String routeImportDone(int inserted, int updated, int deleted, int unchanged);

  /// No description provided for @routeImportFailed.
  ///
  /// In de, this message translates to:
  /// **'Import abgebrochen, nichts geändert. {count} Fehler, zuerst Zeile {line}: {message}'**
  String routeImportFailed(int count, int line, String message);

  /// No description provided for @startStatLead.
  ///
  /// In de, this message translates to:
  /// **'Vorstieg'**
  String get startStatLead;

  /// No description provided for @startActionWatchlist.
  ///
  /// In de, this message translates to:
  /// **'Merkliste ({count})'**
  String startActionWatchlist(int count);

  /// No description provided for @startRingSemantics.
  ///
  /// In de, this message translates to:
  /// **'Jahresziel: {done} von {goal} Gipfeln'**
  String startRingSemantics(int done, int goal);

  /// No description provided for @startRingSummits.
  ///
  /// In de, this message translates to:
  /// **'Gipfel'**
  String get startRingSummits;

  /// No description provided for @startLatestTours.
  ///
  /// In de, this message translates to:
  /// **'Letzte Touren'**
  String get startLatestTours;

  /// No description provided for @startCalendarTitle.
  ///
  /// In de, this message translates to:
  /// **'Kletter-Tage'**
  String get startCalendarTitle;

  /// No description provided for @startCalendarSemantics.
  ///
  /// In de, this message translates to:
  /// **'Letzte {weeks} Wochen: {days} Kletter-Tage, {tours} Touren'**
  String startCalendarSemantics(int weeks, int days, int tours);

  /// No description provided for @startAnniversaryTitle.
  ///
  /// In de, this message translates to:
  /// **'{years, plural, =1{Heute vor einem Jahr} other{Heute vor {years} Jahren}}'**
  String startAnniversaryTitle(int years);

  /// No description provided for @startHardestLeadTitle.
  ///
  /// In de, this message translates to:
  /// **'Schwerster Vorstieg {year}'**
  String startHardestLeadTitle(String year);

  /// No description provided for @startAreasTitle.
  ///
  /// In de, this message translates to:
  /// **'Gebiete {year}'**
  String startAreasTitle(String year);

  /// No description provided for @startAreaLine.
  ///
  /// In de, this message translates to:
  /// **'{tours, plural, =1{1 Tour} other{{tours} Touren}} · {summits, plural, =1{1 Gipfel} other{{summits} Gipfel}}'**
  String startAreaLine(int tours, int summits);

  /// No description provided for @startMilestoneTitle.
  ///
  /// In de, this message translates to:
  /// **'Meilenstein'**
  String get startMilestoneTitle;

  /// No description provided for @startMilestoneReached.
  ///
  /// In de, this message translates to:
  /// **'{count} Gipfel erreicht'**
  String startMilestoneReached(int count);

  /// No description provided for @startMilestoneNext.
  ///
  /// In de, this message translates to:
  /// **'Noch {left} bis {next} Gipfel'**
  String startMilestoneNext(int left, int next);

  /// No description provided for @startChecklistTitle.
  ///
  /// In de, this message translates to:
  /// **'Los geht\'s'**
  String get startChecklistTitle;

  /// No description provided for @startChecklistName.
  ///
  /// In de, this message translates to:
  /// **'Namen setzen'**
  String get startChecklistName;

  /// No description provided for @startChecklistGoal.
  ///
  /// In de, this message translates to:
  /// **'Jahresziel setzen'**
  String get startChecklistGoal;

  /// No description provided for @startChecklistTour.
  ///
  /// In de, this message translates to:
  /// **'Erste Tour eintragen'**
  String get startChecklistTour;

  /// No description provided for @startChecklistDone.
  ///
  /// In de, this message translates to:
  /// **'erledigt'**
  String get startChecklistDone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
