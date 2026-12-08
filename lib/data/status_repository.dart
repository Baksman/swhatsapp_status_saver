import 'dart:io';

/// Finds locally cached WhatsApp status media on Android devices.
class StatusRepository {
  static const _legacyDirectory =
      '/storage/emulated/0/WhatsApp/Media/.Statuses';
  static const _scopedDirectory =
      '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses';
  static const _picturesDirectory =
      '/storage/emulated/0/Pictures/WhatsApp Status Saver';
  static const _moviesDirectory =
      '/storage/emulated/0/Movies/WhatsApp Status Saver';

  Future<List<File>> images() =>
      _mediaFiles([_scopedDirectory, _legacyDirectory],
          extensions: const ['.jpg', '.jpeg', '.png', '.gif']);

  Future<List<File>> videos() => _mediaFiles(
        [_scopedDirectory, _legacyDirectory],
        extensions: const ['.mp4', '.mov', '.mkv'],
      );

  Future<List<File>> savedMedia() => _mediaFiles(
        [_picturesDirectory, _moviesDirectory],
        extensions: const [
          '.jpg',
          '.jpeg',
          '.png',
          '.gif',
          '.mp4',
          '.mov',
          '.mkv'
        ],
      );

  Future<bool> hasStatusDirectory() async =>
      (await _firstExistingDirectory([_scopedDirectory, _legacyDirectory])) !=
      null;

  Future<List<File>> _mediaFiles(
    List<String> paths, {
    required List<String> extensions,
  }) async {
    final files = <File>[];
    for (final path in paths) {
      final directory = Directory(path);
      if (!await directory.exists()) continue;
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File &&
            extensions.any(
                (extension) => entity.path.toLowerCase().endsWith(extension))) {
          files.add(entity);
        }
      }
    }
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  Future<Directory?> _firstExistingDirectory(List<String> paths) async {
    for (final path in paths) {
      final directory = Directory(path);
      if (await directory.exists()) return directory;
    }
    return null;
  }
}
