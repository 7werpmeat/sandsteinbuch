import 'partner.dart';

abstract interface class PartnerRepository {
  Stream<List<Partner>> watchAll();

  Future<List<Partner>> getAllPartners();

  Future<int> createPartner(String name);

  Future<void> renamePartner(int partnerId, String name);

  /// Removes the partner and its tour links; the tours themselves stay.
  Future<void> deletePartner(int partnerId);
}
