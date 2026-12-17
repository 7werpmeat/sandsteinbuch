import 'dart:convert';

import 'route_importer.dart';
import 'saxon_grade.dart';

const String routeImportFormatName = 'gipfelbuch-routes';
const int routeImportFormatVersion = 1;

/// Format `gipfelbuch-routes` v1 as JSON. See docs/route-import-format.md.
class JsonRouteImporter implements RouteImporter {
  const JsonRouteImporter();

  @override
  RouteImportBatch parse(String text) {
    final issues = <RouteImportIssue>[];
    final routes = <ImportedRoute>[];
    final seenIds = <String>{};
    Object? root;
    try {
      root = jsonDecode(text);
    } on FormatException catch (error) {
      return RouteImportBatch(
        source: _checkSource(const {}, issues),
        routes: const [],
        issues: [RouteImportIssue(0, 'Kein gültiges JSON: ${error.message}')],
      );
    }
    if (root is! Map<String, Object?>) {
      issues.add(const RouteImportIssue(0, 'Wurzel muss ein JSON-Objekt sein'));
      return RouteImportBatch(
        source: _checkSource(const {}, issues),
        routes: const [],
        issues: issues,
      );
    }
    if (root['format'] != routeImportFormatName) {
      issues.add(
        const RouteImportIssue(0, 'Format ist nicht "gipfelbuch-routes"'),
      );
    }
    if (root['version'] != routeImportFormatVersion) {
      issues.add(
        RouteImportIssue(
          0,
          'Version ${root['version']} wird nicht unterstützt (erwartet 1)',
        ),
      );
    }
    final sourceValues = root['source'];
    final source = _checkSource(
      sourceValues is Map<String, Object?> ? sourceValues : const {},
      issues,
    );
    final entries = root['routes'];
    if (entries is! List) {
      issues.add(const RouteImportIssue(0, '"routes" muss eine Liste sein'));
    } else {
      for (var index = 0; index < entries.length; index++) {
        final line = index + 1;
        final entry = entries[index];
        if (entry is! Map<String, Object?>) {
          issues.add(RouteImportIssue(line, 'Eintrag ist kein Objekt'));
          continue;
        }
        final route = _checkRoute(line, entry, seenIds, issues);
        if (route != null) routes.add(route);
      }
    }
    return RouteImportBatch(source: source, routes: routes, issues: issues);
  }
}

/// Same content as the JSON format, one route per CSV row (RFC 4180 quoting).
/// Source metadata comes first as `#source=`, `#dataVersion=`, `#license=`.
class CsvRouteImporter implements RouteImporter {
  const CsvRouteImporter();

  static const List<String> columns = [
    'externalId',
    'name',
    'summit',
    'area',
    'grade',
    'description',
    'deleted',
  ];

  static const Map<String, String> _metadataKeys = {
    'source': 'name',
    'dataVersion': 'dataVersion',
    'license': 'license',
  };

  @override
  RouteImportBatch parse(String text) {
    final issues = <RouteImportIssue>[];
    final routes = <ImportedRoute>[];
    final seenIds = <String>{};
    final metadata = <String, Object?>{};
    final records = _parseCsv(
      text.startsWith('﻿') ? text.substring(1) : text,
      issues,
    );

    var index = 0;
    for (; index < records.length; index++) {
      final record = records[index];
      if (record.fields.length == 1 && record.fields.first.isEmpty) continue;
      if (!record.fields.first.startsWith('#')) break;
      final line = record.fields.join(',');
      final equals = line.indexOf('=');
      final key = equals < 0 ? '' : line.substring(1, equals).trim();
      final mapped = _metadataKeys[key];
      if (mapped == null) {
        issues.add(RouteImportIssue(record.line, 'Unbekannte Metadatenzeile'));
      } else {
        metadata[mapped] = line.substring(equals + 1).trim();
      }
    }
    final source = _checkSource(metadata, issues);

    if (index >= records.length) {
      issues.add(const RouteImportIssue(0, 'Kopfzeile fehlt'));
      return RouteImportBatch(source: source, routes: routes, issues: issues);
    }
    final header = records[index];
    final position = <String, int>{};
    for (var i = 0; i < header.fields.length; i++) {
      position[header.fields[i].trim()] = i;
    }
    for (final column in columns) {
      if (!position.containsKey(column)) {
        issues.add(
          RouteImportIssue(
            header.line,
            'Spalte "$column" fehlt in der Kopfzeile',
          ),
        );
      }
    }
    if (issues.any((issue) => issue.line == header.line)) {
      return RouteImportBatch(source: source, routes: routes, issues: issues);
    }

    for (index++; index < records.length; index++) {
      final record = records[index];
      if (record.fields.length == 1 && record.fields.first.isEmpty) continue;
      if (record.fields.length != header.fields.length) {
        issues.add(
          RouteImportIssue(
            record.line,
            'Erwartet ${header.fields.length} Felder, gefunden '
            '${record.fields.length}',
          ),
        );
        continue;
      }
      final values = <String, Object?>{
        for (final column in columns) column: record.fields[position[column]!],
      };
      final route = _checkRoute(record.line, values, seenIds, issues);
      if (route != null) routes.add(route);
    }
    return RouteImportBatch(source: source, routes: routes, issues: issues);
  }
}

/// Checks name, summit, area, grade, description and deleted of one row. A
/// legacy "pitches" value is ignored. Values may be JSON types or CSV strings. Returns null when invalid.
ImportedRoute? _checkRoute(
  int line,
  Map<String, Object?> values,
  Set<String> seenIds,
  List<RouteImportIssue> issues,
) {
  final problems = <String>[];
  String text(String key) {
    final value = values[key];
    final trimmed = value is String ? value.trim() : '';
    if (trimmed.isEmpty) problems.add('Pflichtfeld "$key" fehlt oder ist leer');
    return trimmed;
  }

  final externalId = text('externalId');
  final name = text('name');
  final summit = text('summit');
  final area = text('area');
  final gradeText = text('grade');
  final grade = SaxonGrade.tryParse(gradeText);
  if (gradeText.isNotEmpty && grade == null) {
    problems.add('Grad "$gradeText" ist kein gültiger Saxon-Grad');
  }
  final descriptionValue = values['description'];
  if (descriptionValue != null && descriptionValue is! String) {
    problems.add('"description" muss Text sein');
  }
  final description = descriptionValue is String ? descriptionValue.trim() : '';
  final deletedValue = values['deleted'];
  final deleted = switch (deletedValue) {
    bool() => deletedValue,
    String() => switch (deletedValue.trim()) {
      'true' => true,
      'false' => false,
      _ => null,
    },
    _ => null,
  };
  if (deleted == null) problems.add('"deleted" muss true oder false sein');
  if (externalId.isNotEmpty && !seenIds.add(externalId)) {
    problems.add('externalId "$externalId" kommt in der Datei mehrfach vor');
  }

  for (final message in problems) {
    issues.add(RouteImportIssue(line, message));
  }
  if (problems.isNotEmpty) return null;
  return ImportedRoute(
    externalId: externalId,
    name: name,
    summit: summit,
    area: area,
    grade: grade!.label,
    description: description,
    deleted: deleted!,
  );
}

/// Reads "name", "dataVersion" and "license"; each missing value is an issue.
RouteSourceInfo _checkSource(
  Map<String, Object?> values,
  List<RouteImportIssue> issues,
) {
  String field(String key) {
    final value = values[key];
    final trimmed = value is String ? value.trim() : '';
    if (trimmed.isEmpty) {
      issues.add(
        RouteImportIssue(0, 'Quellen-Feld "$key" fehlt oder ist leer'),
      );
    }
    return trimmed;
  }

  return RouteSourceInfo(
    name: field('name'),
    dataVersion: field('dataVersion'),
    license: field('license'),
  );
}

class _CsvRecord {
  const _CsvRecord(this.line, this.fields);

  final int line;
  final List<String> fields;
}

/// RFC 4180: quoted fields may contain commas, line breaks and `""`.
/// Accepts LF, CRLF and CR. An open quote at the end is reported as an issue.
List<_CsvRecord> _parseCsv(String text, List<RouteImportIssue> issues) {
  final records = <_CsvRecord>[];
  var fields = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var line = 1;
  var recordLine = 1;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (inQuotes) {
      if (char == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        if (char == '\n') line++;
        field.write(char);
      }
    } else if (char == '"') {
      inQuotes = true;
    } else if (char == ',') {
      fields.add(field.toString());
      field.clear();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      fields.add(field.toString());
      field.clear();
      records.add(_CsvRecord(recordLine, fields));
      fields = <String>[];
      line++;
      recordLine = line;
    } else {
      field.write(char);
    }
  }
  if (inQuotes) {
    issues.add(
      RouteImportIssue(recordLine, 'Anführungszeichen nicht geschlossen'),
    );
  }
  if (field.isNotEmpty || fields.isNotEmpty) {
    fields.add(field.toString());
    records.add(_CsvRecord(recordLine, fields));
  }
  return records;
}
