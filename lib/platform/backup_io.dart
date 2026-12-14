import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// The platform side of backups; tests replace it.
class BackupIo {
  const BackupIo();

  /// Where exports and extracted restores are written.
  Future<Directory> tempDir() => getTemporaryDirectory();

  /// Where the database (and its before-restore copy) lives.
  Future<Directory> docsDir() => getApplicationDocumentsDirectory();

  /// Bytes of a file the user picks; null when cancelled.
  Future<Uint8List?> pickFile() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Виберіть .obrbackup');
    if (file == null) return null;
    try {
      return await file.xFile.readAsBytes();
    } finally {
      await FilePicker.clearTemporaryFiles();
    }
  }

  /// Opens the system share sheet for [file].
  Future<void> share(File file) => SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
}

final backupIoProvider = Provider<BackupIo>((ref) => const BackupIo());
