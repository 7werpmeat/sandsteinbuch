import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/backup/presentation/backup_page.dart';
import '../../features/feedback/presentation/feedback_page.dart';
import '../../features/home/presentation/start_page.dart';
import '../../features/log/presentation/tour_book_page.dart';
import '../../features/log/presentation/tour_create_page.dart';
import '../../features/profile/presentation/about_page.dart';
import '../../features/profile/presentation/legal_notice_page.dart';
import '../../features/profile/presentation/privacy_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/routes/presentation/route_detail_page.dart';
import '../../features/routes/presentation/route_search_page.dart';
import '../../features/stats/presentation/statistics_page.dart';
import 'navigation_shell_scaffold.dart';
import 'route_paths.dart';

abstract final class AppRouter {
  static final GoRouter router = createRouter();

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: RoutePaths.start,
      routes: [
        GoRoute(
          path: RoutePaths.login,
          builder: (context, state) => const LoginPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              NavigationShellScaffold(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.start,
                  builder: (context, state) => const StartPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.search,
                  builder: (context, state) => RouteSearchPage(
                    onlyWatchlist:
                        state.uri.queryParameters['watchlist'] == '1',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.tours,
                  builder: (context, state) => const TourBookPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.statistics,
                  builder: (context, state) => const StatisticsPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.profile,
                  builder: (context, state) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: RoutePaths.routeDetails,
          builder: (context, state) =>
              RouteDetailPage(routeId: state.pathParameters['routeId']!),
        ),
        GoRoute(
          path: RoutePaths.createTour,
          builder: (context, state) => TourCreatePage(
            initialRouteId: int.tryParse(
              state.uri.queryParameters['routeId'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: RoutePaths.editTour,
          builder: (context, state) => TourCreatePage(
            tourId: int.parse(state.pathParameters['tourId']!),
          ),
        ),
        GoRoute(
          path: RoutePaths.feedback,
          builder: (context, state) => const FeedbackPage(),
        ),
        GoRoute(
          path: RoutePaths.backup,
          builder: (context, state) => const BackupPage(),
        ),
        GoRoute(
          path: RoutePaths.privacy,
          builder: (context, state) => const PrivacyPage(),
        ),
        GoRoute(
          path: RoutePaths.legalNotice,
          builder: (context, state) => const LegalNoticePage(),
        ),
        GoRoute(
          path: RoutePaths.about,
          builder: (context, state) => const AboutPage(),
        ),
      ],
    );
  }
}
