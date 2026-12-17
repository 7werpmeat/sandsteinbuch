import 'dart:convert';

import '../../log/domain/tour.dart';
import '../../log/domain/tour_book_entry.dart';

const String backupFormatName = 'gipfelbuch-export';
const int backupFormatVersion = 1;
const int maxBackupNotesLength = 1000;

enum BackupError {
  notJson,
  wrongFormat,
  unsupportedVersion,
  invalidField,
  brokenReference,
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.code, [this.detail = '']);

  final BackupError code;
  final String detail;

  @override
  String toString() => 'BackupFormatException(${code.name}): $detail';
}

class BackupRoute {
  const BackupRoute({
    required this.id,
    required this.name,
    required this.summit,
    required this.area,
    required this.grade,
    required this.description,
    required this.isSample,
    this.externalId,
    this.deleted = false,
  });

  final int id;
  final String name;
  final String summit;
  final String area;
  final String grade;
  final String description;
  final bool isSample;

  /// Stable id from a route import file. Null for local and sample routes.
  final String? externalId;

  /// Soft-deleted route. Only applied when an import creates the route.
  final bool deleted;
}

class BackupPartner {
  const BackupPartner({required this.id, required this.name});

  final int id;
  final String name;
}

class BackupTour {
  BackupTour({
    required this.id,
    required this.routeId,
    required DateTime date,
    required this.style,
    required this.notes,
    required this.partnerIds,
  }) : date = DateTime(date.year, date.month, date.day);

  final int id;
  final int routeId;
  final DateTime date;
  final TourStyle style;
  final String notes;
  final List<int> partnerIds;
}

class BackupData {
  BackupData({
    required DateTime exportedOn,
    required this.routes,
    required this.partners,
    required this.tours,
    required this.watchlist,
  }) : exportedOn = DateTime(exportedOn.year, exportedOn.month, exportedOn.day);

  final DateTime exportedOn;
  final List<BackupRoute> routes;
  final List<BackupPartner> partners;
  final List<BackupTour> tours;
  final List<int> watchlist;
}

String formatBackupDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  final year = date.year.toString().padLeft(4, '0');
  return '$year-${two(date.month)}-${two(date.day)}';
}

String encodeBackupJson(BackupData data) {
  final map = <String, Object?>{
    'format': backupFormatName,
    'version': backupFormatVersion,
    'exportedOn': formatBackupDate(data.exportedOn),
    'routes': [
      for (final route in data.routes)
        {
          'id': route.id,
          'name': route.name,
          'summit': route.summit,
          'area': route.area,
          'grade': route.grade,
          'description': route.description,
          'isSample': route.isSample,
          if (route.externalId != null) 'externalId': route.externalId,
          'deleted': route.deleted,
        },
    ],
    'partners': [
      for (final partner in data.partners)
        {'id': partner.id, 'name': partner.name},
    ],
    'tours': [
      for (final tour in data.tours)
        {
          'id': tour.id,
          'routeId': tour.routeId,
          'date': formatBackupDate(tour.date),
          'style': tour.style.databaseValue,
          'notes': tour.notes,
          'partnerIds': tour.partnerIds,
        },
    ],
    'watchlist': data.watchlist,
  };
  return const JsonEncoder.withIndent('  ').convert(map);
}

BackupData decodeBackupJson(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    throw const BackupFormatException(BackupError.notJson);
  }
  if (decoded is! Map<String, Object?>) {
    throw const BackupFormatException(BackupError.wrongFormat);
  }
  if (decoded['format'] != backupFormatName) {
    throw const BackupFormatException(BackupError.wrongFormat);
  }
  final version = _int(decoded, 'version');
  if (version != backupFormatVersion) {
    throw BackupFormatException(
      BackupError.unsupportedVersion,
      'version $version',
    );
  }

  final today = _today();
  final exportedOn = _date(decoded, 'exportedOn', today);

  final routes = [for (final raw in _list(decoded, 'routes')) _route(raw)];
  _checkUnique([for (final r in routes) r.id], 'routes.id');
  _checkUnique([
    for (final r in routes)
      if (r.externalId != null) r.externalId!,
  ], 'routes.externalId');
  final partners = [
    for (final raw in _list(decoded, 'partners')) _partner(raw),
  ];
  _checkUnique([for (final p in partners) p.id], 'partners.id');

  final routeIds = {for (final r in routes) r.id};
  final partnerIds = {for (final p in partners) p.id};
  final tours = [
    for (final raw in _list(decoded, 'tours'))
      _tour(raw, today, routeIds, partnerIds),
  ];
  _checkUnique([for (final t in tours) t.id], 'tours.id');

  final watchlist = [
    for (final raw in _list(decoded, 'watchlist'))
      _ref(raw, routeIds, 'watchlist'),
  ];

  return BackupData(
    exportedOn: exportedOn,
    routes: routes,
    partners: partners,
    tours: tours,
    watchlist: watchlist,
  );
}

/// Tour list as CSV (RFC 4180, CRLF line endings, header included).
String encodeToursCsv(List<TourBookEntry> entries) {
  final buffer = StringBuffer(
    'date,route,summit,area,grade,style,partners,notes\r\n',
  );
  for (final entry in entries) {
    final fields = [
      formatBackupDate(entry.tour.date),
      entry.route.name,
      entry.route.summit,
      entry.route.area,
      entry.route.grade,
      entry.tour.style.databaseValue,
      entry.partners.map((partner) => partner.name).join('; '),
      entry.tour.notes,
    ];
    buffer.write('${fields.map(_csvField).join(',')}\r\n');
  }
  return buffer.toString();
}

String _csvField(String value) {
  final needsQuotes =
      value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r');
  if (!needsQuotes) return value;
  return '"${value.replaceAll('"', '""')}"';
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

BackupFormatException _invalid(String field) =>
    BackupFormatException(BackupError.invalidField, field);

Map<String, Object?> _object(Object? raw, String field) {
  if (raw is! Map<String, Object?>) throw _invalid(field);
  return raw;
}

Object? _field(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) throw _invalid(key);
  return map[key];
}

int _int(Map<String, Object?> map, String key) {
  final value = _field(map, key);
  if (value is! int) throw _invalid(key);
  return value;
}

String _string(Map<String, Object?> map, String key) {
  final value = _field(map, key);
  if (value is! String) throw _invalid(key);
  return value;
}

/// Non-empty text (after trimming).
String _text(Map<String, Object?> map, String key) {
  final value = _string(map, key);
  if (value.trim().isEmpty) throw _invalid(key);
  return value;
}

List<Object?> _list(Map<String, Object?> map, String key) {
  final value = _field(map, key);
  if (value is! List) throw _invalid(key);
  return value;
}

DateTime _date(Map<String, Object?> map, String key, DateTime today) {
  final value = _text(map, key);
  if (!_datePattern.hasMatch(value)) throw _invalid(key);
  final parsed = DateTime.tryParse(value);
  // Rejects impossible dates such as 2025-02-30, which Dart rolls over.
  if (parsed == null || formatBackupDate(parsed) != value) {
    throw _invalid(key);
  }
  final day = DateTime(parsed.year, parsed.month, parsed.day);
  if (day.isAfter(today)) throw _invalid(key);
  return day;
}

int _ref(Object? raw, Set<int> validIds, String field) {
  if (raw is! int) throw _invalid(field);
  if (!validIds.contains(raw)) {
    throw BackupFormatException(BackupError.brokenReference, field);
  }
  return raw;
}

void _checkUnique<T>(List<T> values, String field) {
  if (values.toSet().length != values.length) throw _invalid(field);
}

BackupRoute _route(Object? raw) {
  final map = _object(raw, 'routes');
  return BackupRoute(
    id: _int(map, 'id'),
    name: _text(map, 'name'),
    summit: _text(map, 'summit'),
    area: _text(map, 'area'),
    grade: _text(map, 'grade'),
    description: _string(map, 'description'),
    isSample: _bool(map, 'isSample'),
    // Optional (added in P08): v1 files written before that stay valid.
    externalId: _optionalText(map, 'externalId'),
    deleted: _optionalBool(map, 'deleted'),
  );
}

bool _bool(Map<String, Object?> map, String key) {
  final value = _field(map, key);
  if (value is! bool) throw _invalid(key);
  return value;
}

/// Absent or null gives null; otherwise non-empty text.
String? _optionalText(Map<String, Object?> map, String key) {
  if (map[key] == null) return null;
  return _text(map, key);
}

bool _optionalBool(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) return false;
  return _bool(map, key);
}

BackupPartner _partner(Object? raw) {
  final map = _object(raw, 'partners');
  return BackupPartner(id: _int(map, 'id'), name: _text(map, 'name'));
}

BackupTour _tour(
  Object? raw,
  DateTime today,
  Set<int> routeIds,
  Set<int> partnerIds,
) {
  final map = _object(raw, 'tours');
  final notes = _string(map, 'notes');
  if (notes.runes.length > maxBackupNotesLength) throw _invalid('notes');
  return BackupTour(
    id: _int(map, 'id'),
    routeId: _ref(_field(map, 'routeId'), routeIds, 'routeId'),
    date: _date(map, 'date', today),
    style: _style(_text(map, 'style')),
    notes: notes,
    partnerIds: [
      for (final ref in _list(map, 'partnerIds'))
        _ref(ref, partnerIds, 'partnerIds'),
    ],
  );
}

TourStyle _style(String value) {
  for (final style in TourStyle.values) {
    if (style.databaseValue == value) return style;
  }
  throw _invalid('style');
}
