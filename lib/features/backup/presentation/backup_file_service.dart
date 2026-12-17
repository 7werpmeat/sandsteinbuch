import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// System dialogs for backup files; replaced by a fake in tests.
abstract interface class BackupFileService {
  /// Returns false when the user cancelled.
  Future<bool> save(String fileName, String text, String mimeType);

  Future<void> share(String fileName, String text, String mimeType);

  /// Text of a picked `.json` file, or null when cancelled.
  Future<String?> pickJson();

  /// Text and extension of a picked file with one of [extensions].
  Future<({String text, String extension})?> pickText(List<String> extensions);
}

class PlatformBackupFileService implements BackupFileService {
  const PlatformBackupFileService();

  @override
  Future<bool> save(String fileName, String text, String mimeType) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(text)),
      mimeType: mimeType,
    );
    return uri != null;
  }

  @override
  Future<void> share(String fileName, String text, String mimeType) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(text)),
            mimeType: mimeType,
          ),
        ],
        fileNameOverrides: [fileName],
      ),
    );
  }

  @override
  Future<({String text, String extension})?> pickText(
    List<String> extensions,
  ) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    return (
      text: utf8.decode(await file.readAsBytes(), allowMalformed: true),
      extension: (file.extension ?? '').toLowerCase(),
    );
  }

  @override
  Future<String?> pickJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    // Malformed UTF-8 becomes U+FFFD and then fails JSON validation.
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }
}

final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const PlatformBackupFileService(),
);
