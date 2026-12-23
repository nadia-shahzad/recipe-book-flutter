import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Keeps cover photos that the user picks from the gallery in the app's
/// permanent storage, so they survive "Clear cache" and low-storage clean-ups.
class CoverPhotoStore {
  static const String _folder = 'cover_photos';

  static Future<Directory> _directory() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, _folder));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Copies the picked file into permanent storage and returns the new path.
  static Future<String> save(String sourcePath) async {
    final dir = await _directory();
    final ext = p.extension(sourcePath);
    final name = 'cover_${DateTime.now().microsecondsSinceEpoch}${ext.isEmpty ? '.jpg' : ext}';
    final copy = await File(sourcePath).copy(p.join(dir.path, name));
    return copy.path;
  }

  /// Deletes [path], but only when it is one of the photos stored by this class
  /// (never a bundled asset, a gallery original or anything else).
  static Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final dir = await _directory();
      if (!p.isWithin(dir.path, path)) return;
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // A photo that cannot be deleted is harmless; ignore.
    }
  }
}
