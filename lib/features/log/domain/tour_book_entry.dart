import '../../routes/domain/climbing_route.dart';
import 'partner.dart';
import 'tour.dart';

class TourBookEntry {
  const TourBookEntry({
    required this.tour,
    required this.route,
    required this.partners,
  });

  final Tour tour;
  final ClimbingRoute route;
  final List<Partner> partners;
}
