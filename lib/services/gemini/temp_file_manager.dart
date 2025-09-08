import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class TempFileManager {
  /// Get system temp directory (cache dir)
  static Future<Directory> _getTempDir() async {
    return await getTemporaryDirectory();
  }

  /// Generate a unique file path in temp dir with given extension and optional prefix
  static Future<String> generateTempFilePath({required String extension, String? prefix}) async {
    final dir = await _getTempDir();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename = '${prefix ?? 'temp'}_$timestamp.$extension';
    return p.join(dir.path, filename);
  }

  /// Write byte data to a named file in temp directory
  static Future<File> writeBytesToTempFile(Uint8List data, String filename) async {
    final dir = await _getTempDir();
    final file = File(p.join(dir.path, filename));
    return await file.writeAsBytes(data, flush: true);
  }

  /// Delete a specific File object
  static Future<void> deleteFile(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
        debugPrint('Deleted file: ${file.path}');
      }
    } catch (e) {
      debugPrint('Error deleting file: $e');
    }
  }

  /// Delete a file using just its path
  static Future<void> deleteFileByPath(String path) async {
    final file = File(path);
    await deleteFile(file);
  }

  /// List all files in your app’s cache directory
  static Future<List<FileSystemEntity>> listTempFiles() async {
    final dir = await _getTempDir();
    return dir.listSync();
  }

  /// Cautiously delete all files in cache (use with care)
  static Future<void> clearTempDir() async {
    final dir = await _getTempDir();
    try {
      final files = dir.listSync();
      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
      debugPrint('Temp directory cleared.');
    } catch (e) {
      debugPrint('Error clearing temp directory: $e');
    }
  }
}
