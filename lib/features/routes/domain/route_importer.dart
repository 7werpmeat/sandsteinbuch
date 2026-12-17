/// Route import (P08): pure Dart types. Formats live in route_import_formats.dart.
library;

class RouteSourceInfo {
  const RouteSourceInfo({
    required this.name,
    required this.dataVersion,
    required this.license,
  });

  final String name;
  final String dataVersion;
  final String license;
}

class ImportedRoute {
  const ImportedRoute({
    required this.externalId,
    required this.name,
    required this.summit,
    required this.area,
    required this.grade,
    required this.description,
    required this.deleted,
  });

  final String externalId;
  final String name;
  final String summit;
  final String area;

  /// Normalised Saxon grade label (see SaxonGrade.label).
  final String grade;
  final String description;

  /// True marks the route as withdrawn (soft delete), never a hard delete.
  final bool deleted;
}

/// One problem. [line] is the 1-based CSV line or the 1-based JSON list index;
/// 0 means the problem concerns the whole file (metadata, format, version).
class RouteImportIssue {
  const RouteImportIssue(this.line, this.message);

  final int line;
  final String message;

  @override
  String toString() => 'Zeile $line: $message';
}

class RouteImportBatch {
  const RouteImportBatch({
    required this.source,
    required this.routes,
    required this.issues,
  });

  final RouteSourceInfo source;
  final List<ImportedRoute> routes;
  final List<RouteImportIssue> issues;
}

class RouteImportResult {
  const RouteImportResult({
    required this.inserted,
    required this.updated,
    required this.deleted,
    required this.unchanged,
    required this.skipped,
  });

  final int inserted;
  final int updated;

  /// Routes that switched to deleted in this import.
  final int deleted;
  final int unchanged;

  /// Routes with deleted=true that are not known locally. Nothing is written.
  final int skipped;
}

/// Parses a route file. [parse] never throws; it collects [RouteImportIssue]s.
abstract interface class RouteImporter {
  RouteImportBatch parse(String text);
}

/// Thrown by applyRouteImport when a batch has issues; nothing is written.
class RouteImportException implements Exception {
  const RouteImportException(this.issues);

  final List<RouteImportIssue> issues;

  @override
  String toString() =>
      'RouteImportException: ${issues.map((issue) => issue.toString()).join('; ')}';
}
