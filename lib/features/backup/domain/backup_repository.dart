import 'backup_data.dart';

class ImportPreview {
  const ImportPreview({
    required this.newRoutes,
    required this.newPartners,
    required this.newTours,
    required this.duplicateTours,
  });

  final int newRoutes;
  final int newPartners;
  final int newTours;
  final int duplicateTours;

  bool get isEmpty => newRoutes + newPartners + newTours == 0;
}

abstract interface class BackupRepository {
  Future<BackupData> exportData();

  /// Computes what an import would write. Writes nothing.
  Future<ImportPreview> previewImport(BackupData data);

  /// Writes atomically in one transaction and returns what was written.
  Future<ImportPreview> importData(BackupData data);
}
