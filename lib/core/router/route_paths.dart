abstract final class RoutePaths {
  static const String login = '/login';
  static const String start = '/';
  static const String search = '/search';
  static const String tours = '/tours';
  static const String statistics = '/statistics';
  static const String profile = '/profile';
  static const String routeDetails = '/routes/:routeId';
  static const String createTour = '/tours/new';
  static const String editTour = '/tours/:tourId/edit';
  static const String feedback = '/feedback';
  static const String about = '/about';
  static const String backup = '/backup';
  static const String privacy = '/privacy';
  static const String legalNotice = '/legal-notice';

  static String routeDetailsPath(int routeId) => '/routes/$routeId';

  static String createTourForRoute(int routeId) =>
      '$createTour?routeId=$routeId';

  static String editTourPath(int tourId) => '/tours/$tourId/edit';
}
