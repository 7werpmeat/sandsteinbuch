// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sandsteinbuch';

  @override
  String get loginTitle => 'Login';

  @override
  String get startTitle => 'Home';

  @override
  String get routeSearchTitle => 'Route search';

  @override
  String get routeDetailTitle => 'Route details';

  @override
  String get tourCreateTitle => 'Add tour';

  @override
  String get tourBookTitle => 'Tour logbook';

  @override
  String get tourBookEmpty => 'No tours recorded yet.';

  @override
  String get tourBookNoFilterResults => 'No tours match these filters.';

  @override
  String get tourBookClearFiltersAction => 'Clear filters';

  @override
  String get tourBookLoadError => 'Tours could not be loaded.';

  @override
  String get tourBookNoPartners => 'No partners';

  @override
  String tourBookCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0';
  }

  @override
  String tourBookCountInYear(int count, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0 in $year';
  }

  @override
  String get tourYearFilterLabel => 'Year';

  @override
  String get tourAllYears => 'All years';

  @override
  String get tourStyleFilterLabel => 'Style';

  @override
  String get tourAllStyles => 'All styles';

  @override
  String get tourEditTitle => 'Edit tour';

  @override
  String get tourEditAction => 'Edit';

  @override
  String get tourUpdateAction => 'Save changes';

  @override
  String get tourUpdateError => 'The tour could not be updated.';

  @override
  String get tourDeleteTitle => 'Delete tour?';

  @override
  String get tourDeleteConfirmation =>
      'Do you really want to delete this tour?';

  @override
  String get tourDeleteAction => 'Delete';

  @override
  String get tourDeleteError => 'The tour could not be deleted.';

  @override
  String get tourNotFound => 'This tour could not be found.';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get profileTitle => 'Profile';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get navStart => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navTours => 'Tours';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navProfile => 'Profile';

  @override
  String get placeholderMessage =>
      'Placeholder – the feature will be added later.';

  @override
  String get tourCreateAction => 'Add a tour';

  @override
  String get tourSelectRoute => 'Select route';

  @override
  String get tourRouteLabel => 'Route';

  @override
  String get tourDateLabel => 'Date';

  @override
  String get tourSelectDate => 'Select date';

  @override
  String get tourStyleLabel => 'Style';

  @override
  String get tourStyleVorstieg => 'Lead';

  @override
  String get tourStyleNachstieg => 'Second';

  @override
  String get tourStyleRotpunkt => 'Redpoint';

  @override
  String get tourStyleAlleingang => 'Solo';

  @override
  String get tourPartnersLabel => 'Partners';

  @override
  String get tourAddPartnerAction => 'Add partner';

  @override
  String get tourPartnerNameLabel => 'Name';

  @override
  String get tourPartnerAddError => 'The partner could not be saved.';

  @override
  String get tourPartnersLoadError => 'Partners could not be loaded.';

  @override
  String get tourCancelAction => 'Cancel';

  @override
  String get tourNotesLabel => 'Notes (optional)';

  @override
  String get tourSaveAction => 'Save tour';

  @override
  String get tourRouteRequired => 'Please select a route.';

  @override
  String get tourDateRequired => 'Please select a date.';

  @override
  String get tourDateFutureError => 'The date cannot be in the future.';

  @override
  String get tourSaveError => 'The tour could not be saved. Please try again.';

  @override
  String get tourRoutesLoadError => 'Routes could not be loaded.';

  @override
  String get tourNoRoutesAvailable => 'No routes are available.';

  @override
  String get retryAction => 'Try again';

  @override
  String get feedbackAction => 'Feedback';

  @override
  String get loginAction => 'Login';

  @override
  String get returnToAppAction => 'Return to the app';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeModeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get appLogoTitle => 'App logo';

  @override
  String get logoPaletteWald => 'Forest';

  @override
  String get logoPaletteElbe => 'Elbe Mist';

  @override
  String get logoPaletteSand => 'Sandstone';

  @override
  String get logoPaletteAbend => 'Alpenglow';

  @override
  String get logoPaletteMoos => 'Moss';

  @override
  String get logoPaletteNacht => 'Summit Night';

  @override
  String get logoPaletteBeere => 'Blueberry';

  @override
  String get logoPaletteGranit => 'Granite';

  @override
  String get statsOverview => 'Overview';

  @override
  String get statsGrades => 'Grades';

  @override
  String get statsAreas => 'Areas';

  @override
  String get statsPartners => 'Partners';

  @override
  String startSeason(String year) {
    return 'Season $year';
  }

  @override
  String get startStatTours => 'Tours';

  @override
  String get startStatSummits => 'Summits';

  @override
  String get startLatestTour => 'Latest tour';

  @override
  String startNewSummits(String year) {
    return 'New summits $year';
  }

  @override
  String get startNoNewSummits => 'No new summits this year yet.';

  @override
  String get startEmpty => 'No tours yet. Log your first tour.';

  @override
  String get startLoadError => 'The overview could not be loaded.';

  @override
  String get routeSearchHint => 'Search summit or route';

  @override
  String get routeAreaFilterLabel => 'Area';

  @override
  String get routeAllAreas => 'All areas';

  @override
  String get routeSortName => 'Name';

  @override
  String get routeSortGrade => 'Grade';

  @override
  String get routeSearchNoResults => 'No routes found.';

  @override
  String get routeSampleBadge => 'Sample';

  @override
  String get routeGradeLabel => 'Grade';

  @override
  String get routeDescriptionLabel => 'Description';

  @override
  String get routeTopoPlaceholder => 'Topo coming later.';

  @override
  String routeAscents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ascents of your own',
      one: '1 ascent of your own',
      zero: 'No ascents of your own yet',
    );
    return '$_temp0';
  }

  @override
  String get routeOwnToursTitle => 'My ascents';

  @override
  String get routeNotFound => 'This route was not found.';

  @override
  String get routeGradeAll => 'All grades';

  @override
  String routeGradeRange(String from, String to) {
    return 'Grade $from–$to';
  }

  @override
  String routeSortChip(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get routeNotClimbedFilter => 'Not climbed';

  @override
  String get routeWatchlistFilter => 'Watchlist';

  @override
  String routeClimbedCount(int count) {
    return 'Climbed $count×';
  }

  @override
  String get routeWatchlistAdd => 'Add to watchlist';

  @override
  String get routeWatchlistRemove => 'Remove from watchlist';

  @override
  String get routeSampleFooter =>
      'Sample data · offline · real route data will follow (SBB)';

  @override
  String get routeGradeSheetTitle => 'Grade range';

  @override
  String get doneAction => 'Done';

  @override
  String get routeLogTourAction => 'Log a tour on this route';

  @override
  String get routeClimbedTile => 'climbed';

  @override
  String get statsAllYears => 'All time';

  @override
  String get statsYearLabel => 'Period';

  @override
  String get statsAllTime => 'All years';

  @override
  String get statsEmpty => 'No tours in the selected period.';

  @override
  String get statsHardestLead => 'hardest lead';

  @override
  String get statsLeadShare => 'lead';

  @override
  String get statsMostFrequentGrade => 'most frequent grade';

  @override
  String get statsToursPerMonth => 'Tours per month';

  @override
  String get statsGradePyramid => 'Grade pyramid (lead)';

  @override
  String get statsGradeDistribution => 'All tours by grade';

  @override
  String get statsHardestLeadPerYear => 'Hardest lead per year';

  @override
  String statsInvalidGrades(int count) {
    return '$count tours without a valid grade';
  }

  @override
  String get statsTopPartner => 'Most frequent partner';

  @override
  String statsToursCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0';
  }

  @override
  String statsSummitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count summits',
      one: '1 summit',
    );
    return '$_temp0';
  }

  @override
  String get statsPartnerRanking => 'Partner ranking';

  @override
  String get statsWeekdays => 'Weekdays';

  @override
  String get statsStyles => 'Styles';

  @override
  String get statsNoPartners => 'No tours with partners yet.';

  @override
  String get statsNone => '–';

  @override
  String get startWelcome => 'Welcome back';

  @override
  String startHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get startHelloAnonymous => 'Hello!';

  @override
  String get startGoalTitle => 'Yearly goal';

  @override
  String startGoalProgress(int done, int goal) {
    return '$done of $goal summits';
  }

  @override
  String get startGoalReached => 'Goal reached!';

  @override
  String get startGoalNotSet =>
      'Set a yearly goal: how many summits do you want to climb this year?';

  @override
  String get startGoalSetAction => 'Set goal';

  @override
  String get startRepeatAction => 'Again';

  @override
  String get startRepeatDone => 'Tour logged with today\'s date.';

  @override
  String get profileLocalHint => 'Local profile, no account';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNamePlaceholder => 'Your name';

  @override
  String get profileEditName => 'Change name';

  @override
  String get profilePartnersTitle => 'Climbing partners';

  @override
  String get profileNoPartners => 'No partners yet.';

  @override
  String get profileRenameAction => 'Rename';

  @override
  String get profileRenameTitle => 'Rename partner';

  @override
  String get profileDeletePartnerTitle => 'Delete partner?';

  @override
  String profileDeletePartnerLinked(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$name is linked to $_temp0. The tours stay, only $name is removed from them.';
  }

  @override
  String profileDeletePartnerUnlinked(String name) {
    return '$name will be deleted.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'English';

  @override
  String get goalLabel => 'Yearly goal';

  @override
  String goalValue(int count) {
    return '$count summits';
  }

  @override
  String get goalNone => 'No goal';

  @override
  String get goalDialogLabel => 'Summits per year';

  @override
  String get goalInvalid => 'Please enter a number from 1 to 999.';

  @override
  String get saveAction => 'Save';

  @override
  String get removeAction => 'Remove';

  @override
  String get backupAction => 'Backup & export (JSON/CSV)';

  @override
  String get aboutTitle => 'Data source and licenses';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDataSource =>
      'All routes in this version are invented sample data. Real route data will follow once the Saxon climbing club (SBB) agrees.';

  @override
  String get aboutOffline =>
      'All data stays on this device. The app sends nothing.';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String get aboutSourceCode => 'Source code on GitHub';

  @override
  String get feedbackIntro => 'Help make the app better.';

  @override
  String get feedbackCategoryLabel => 'What is it about?';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackBug => 'Bug';

  @override
  String get feedbackPraise => 'Praise';

  @override
  String get feedbackOther => 'Other';

  @override
  String get feedbackMessageLabel => 'Your message';

  @override
  String get feedbackMessageHint =>
      'What do you like, what is missing, what annoys you?';

  @override
  String get feedbackMessageRequired => 'Please write a message.';

  @override
  String get feedbackRatingLabel => 'How do you like the app?';

  @override
  String feedbackRatingStar(int count) {
    return '$count of 5 stars';
  }

  @override
  String get feedbackDeviceInfo => 'Attach device info';

  @override
  String get feedbackDeviceInfoHint =>
      'App version and operating system · off by default';

  @override
  String get feedbackSendMail => 'Open email draft';

  @override
  String get feedbackCopy => 'Copy text';

  @override
  String get feedbackCopied =>
      'Feedback text copied. You can paste it into an email now.';

  @override
  String get feedbackMailFallback => 'No email app found. The text was copied.';

  @override
  String feedbackSubject(String category) {
    return 'Sandsteinbuch feedback: $category';
  }

  @override
  String feedbackBodyRating(int count) {
    return 'Rating: $count/5';
  }

  @override
  String feedbackBodyDevice(String info) {
    return 'Device: $info';
  }

  @override
  String get backupTitle => 'Backup & export';

  @override
  String get backupIntro =>
      'Your data belongs to you. Save it as a file or move it to another device.';

  @override
  String get backupExportJson => 'Full backup (JSON)';

  @override
  String get backupExportJsonHint =>
      'All tours, routes, partners and the watchlist';

  @override
  String get backupExportCsv => 'Tours as a table (CSV)';

  @override
  String get backupExportCsvHint => 'Opens in Excel or Numbers';

  @override
  String get backupSave => 'Save';

  @override
  String get backupShare => 'Share';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportHint =>
      'Existing data stays; duplicate tours are skipped.';

  @override
  String get backupPreviewTitle => 'Check import';

  @override
  String backupPreviewBody(
    int routes,
    int partners,
    int tours,
    int duplicates,
  ) {
    return '$routes new routes, $partners new partners, $tours new tours. $duplicates tours already exist.';
  }

  @override
  String get backupImportAction => 'Import';

  @override
  String get backupNothingNew => 'This file contains nothing new.';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours imported.',
      one: '1 tour imported.',
    );
    return '$_temp0';
  }

  @override
  String get backupSaved => 'File saved.';

  @override
  String backupError(String reason) {
    return 'The file was not imported: $reason';
  }

  @override
  String get backupErrorNotJson => 'not a valid JSON file.';

  @override
  String get backupErrorWrongFormat => 'not a Sandsteinbuch backup.';

  @override
  String get backupErrorVersion => 'this backup version is not supported.';

  @override
  String get backupErrorField => 'invalid or missing values.';

  @override
  String get backupErrorReference => 'references inside the file do not match.';

  @override
  String get backupFailed => 'Action failed. Nothing was changed.';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyLocalTitle => 'Everything stays on your device';

  @override
  String get privacyLocal =>
      'Sandsteinbuch stores tours, partners, watchlist, photos and settings only on this device.';

  @override
  String get privacyNoAccountTitle => 'No account, no tracking';

  @override
  String get privacyNoAccount =>
      'There is no sign-in, no advertising and no analytics or crash reporting.';

  @override
  String get privacyNetworkTitle => 'No internet connection';

  @override
  String get privacyNetwork =>
      'The app never connects to the internet by itself. Only when you send feedback or share a file does it hand data to the app you choose.';

  @override
  String get privacyDeleteTitle => 'Delete and back up';

  @override
  String get privacyDelete =>
      'Deleting the app deletes all data. Back it up first under Backup & export.';

  @override
  String get legalNoticeTitle => 'Legal notice';

  @override
  String get legalNoticeProviderTitle => 'Information according to § 5 DDG';

  @override
  String get legalNoticeContactTitle => 'Contact';

  @override
  String get legalNoticeEmailLabel => 'Email';

  @override
  String get legalNoticeResponsibleTitle =>
      'Responsible for content according to § 18 (2) MStV';

  @override
  String get tourPhotoLabel => 'Photo';

  @override
  String get tourPhotoCamera => 'Take photo';

  @override
  String get tourPhotoGallery => 'Choose from gallery';

  @override
  String get tourPhotoRemove => 'Remove photo';

  @override
  String get tourPhotoTooLarge => 'The photo is too large (15 MB max).';

  @override
  String get tourPhotoError => 'The photo could not be loaded.';

  @override
  String get aboutSourcesTitle => 'Data sources';

  @override
  String get aboutNoSources =>
      'No real route data imported yet. All routes are invented samples.';

  @override
  String aboutSource(String name, String version, String license) {
    return '$name · version $version · license: $license';
  }

  @override
  String get debugImportRoutes => 'Import routes (development only)';

  @override
  String routeImportDone(
    int inserted,
    int updated,
    int deleted,
    int unchanged,
  ) {
    return '$inserted new, $updated changed, $deleted deleted, $unchanged unchanged.';
  }

  @override
  String routeImportFailed(int count, int line, String message) {
    return 'Import aborted, nothing changed. $count errors, first at line $line: $message';
  }

  @override
  String get startStatLead => 'Lead';

  @override
  String startActionWatchlist(int count) {
    return 'Watchlist ($count)';
  }

  @override
  String startRingSemantics(int done, int goal) {
    return 'Yearly goal: $done of $goal summits';
  }

  @override
  String get startRingSummits => 'summits';

  @override
  String get startLatestTours => 'Latest tours';

  @override
  String get startCalendarTitle => 'Climbing days';

  @override
  String startCalendarSemantics(int weeks, int days, int tours) {
    return 'Last $weeks weeks: $days climbing days, $tours tours';
  }

  @override
  String startAnniversaryTitle(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years ago today',
      one: 'One year ago today',
    );
    return '$_temp0';
  }

  @override
  String startHardestLeadTitle(String year) {
    return 'Hardest lead $year';
  }

  @override
  String startAreasTitle(String year) {
    return 'Areas $year';
  }

  @override
  String startAreaLine(int tours, int summits) {
    String _temp0 = intl.Intl.pluralLogic(
      tours,
      locale: localeName,
      other: '$tours tours',
      one: '1 tour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      summits,
      locale: localeName,
      other: '$summits summits',
      one: '1 summit',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get startMilestoneTitle => 'Milestone';

  @override
  String startMilestoneReached(int count) {
    return '$count summits reached';
  }

  @override
  String startMilestoneNext(int left, int next) {
    return '$left to go until $next summits';
  }

  @override
  String get startChecklistTitle => 'Let\'s get started';

  @override
  String get startChecklistName => 'Set your name';

  @override
  String get startChecklistGoal => 'Set a yearly goal';

  @override
  String get startChecklistTour => 'Log your first tour';

  @override
  String get startChecklistDone => 'done';
}
