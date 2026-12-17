import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../db/app_database.dart';

/// Tour photos as files in a `photos` folder next to the database file
/// (the app's documents directory). The database stores only the file name.
class PhotoStore {
  PhotoStore(this.directory);

  final Directory directory;

  /// Largest accepted photo after the picker downscaled it (P09 size limit).
  static const int maxBytes = 15 * 1024 * 1024;

  /// Folder beside the SQLite file; null for in-memory databases.
  static Future<PhotoStore?> forDatabase(AppDatabase database) async {
    final rows = await database.customSelect('PRAGMA database_list').get();
    final file = rows
        .map((row) => row.read<String>('file'))
        .firstWhere((path) => path.isNotEmpty, orElse: () => '');
    if (file.isEmpty) return null;
    return PhotoStore(Directory('${File(file).parent.path}/photos'));
  }

  /// Saves [bytes] and returns the stored file name.
  Future<String> save(Uint8List bytes, {String extension = 'jpg'}) async {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw ArgumentError.value(bytes.length, 'bytes', 'photo size');
    }
    await directory.create(recursive: true);
    final safeExt = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(extension)
        ? extension
        : 'jpg';
    final random = Random.secure().nextInt(1 << 32).toRadixString(16);
    final name =
        'tour-${DateTime.now().microsecondsSinceEpoch}-$random.$safeExt';
    await File('${directory.path}/$name').writeAsBytes(bytes, flush: true);
    return name;
  }

  /// Absolute file for a stored name; rejects anything that is not a plain
  /// file name so a crafted path cannot escape the photos folder.
  File? resolve(String? name) {
    if (name == null || !RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name)) {
      return null;
    }
    if (name == '.' || name == '..') return null;
    return File('${directory.path}/$name');
  }

  Future<void> delete(String? name) async {
    final file = resolve(name);
    if (file != null && await file.exists()) await file.delete();
  }
}
