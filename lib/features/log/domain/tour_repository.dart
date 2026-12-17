import 'tour_book_entry.dart';
import 'tour.dart';

abstract interface class TourRepository {
  Stream<List<TourBookEntry>> watchAll();

  Stream<TourBookEntry?> watchById(int tourId);

  /// Own tours on one route, newest first.
  Stream<List<TourBookEntry>> watchByRoute(int routeId);

  Future<int> create(Tour tour, {List<int> partnerIds = const []});

  Future<void> update(Tour tour, {List<int> partnerIds = const []});

  Future<void> delete(int tourId);
}
