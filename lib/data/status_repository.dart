import 'dart:io';

import 'package:wa_status_saver/data/imported_media_directory.dart';
import 'package:wa_status_saver/data/media_type.dart';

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

  Future<List<File>> images() async => (await loadMedia()).images;

  Future<List<File>> videos() async => (await loadMedia()).videos;

  Future<List<File>> savedMedia() async => (await loadMedia()).savedMedia;

  /// Scans each location once, classifies media once, then returns every tab's data.
  Future<StatusMedia> loadMedia() async {
    final statusPaths = await _statusDirectories();
    final savedPaths = await _savedDirectories();
    final typedGroups = await Future.wait([
      _typedFiles(statusPaths),
      _typedFiles(savedPaths),
    ]);
    final statusFiles = typedGroups[0];
    final savedFiles = typedGroups[1];
    return StatusMedia(
      hasStatusDirectory: await hasStatusDirectory() || statusFiles.isNotEmpty,
      images: await _sortedFiles(statusFiles, const [MediaType.image]),
      videos: await _sortedFiles(statusFiles, const [MediaType.video]),
      savedMedia: await _sortedFiles(
        savedFiles,
        const [MediaType.image, MediaType.video],
      ),
    );
  }

  Future<bool> hasStatusDirectory() async =>
      Platform.isIOS ||
      (await _firstExistingDirectory([_scopedDirectory, _legacyDirectory])) !=
          null;

  Future<List<String>> _statusDirectories() async {
    final importedDirectory = (await importedMediaDirectory()).path;
    return Platform.isIOS
        ? [importedDirectory]
        : [_scopedDirectory, _legacyDirectory, importedDirectory];
  }

  Future<List<String>> _savedDirectories() async {
    final importedDirectory = (await importedMediaDirectory()).path;
    return Platform.isIOS
        ? [importedDirectory]
        : [_picturesDirectory, _moviesDirectory, importedDirectory];
  }

  Future<List<({File file, MediaType type})>> _typedFiles(
    List<String> paths,
  ) async {
    final candidates = <File>[];
    for (final path in paths) {
      final directory = Directory(path);
      if (!await directory.exists()) continue;
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File) candidates.add(entity);
      }
    }
    return Future.wait(
      candidates.map(
        (file) async =>
            (file: file, type: await MediaTypeDetector.forFile(file)),
      ),
    );
  }

  Future<List<File>> _sortedFiles(
    List<({File file, MediaType type})> typedFiles,
    List<MediaType> allowedTypes,
  ) async {
    final files = typedFiles
        .where((entry) => allowedTypes.contains(entry.type))
        .map((entry) => entry.file)
        .toList();
    final datedFiles = await Future.wait(
      files.map(
        (file) async {
          try {
            return (file: file, modified: await file.lastModified());
          } on FileSystemException {
            return null;
          }
        },
      ),
    );
    final existingFiles =
        datedFiles.whereType<({File file, DateTime modified})>().toList();
    existingFiles.sort((a, b) => b.modified.compareTo(a.modified));
    return existingFiles.map((entry) => entry.file).toList(growable: false);
  }

  Future<Directory?> _firstExistingDirectory(List<String> paths) async {
    for (final path in paths) {
      final directory = Directory(path);
      if (await directory.exists()) return directory;
    }
    return null;
  }
}

class StatusMedia {
  const StatusMedia({
    required this.hasStatusDirectory,
    required this.images,
    required this.videos,
    required this.savedMedia,
  });

  final bool hasStatusDirectory;
  final List<File> images;
  final List<File> videos;
  final List<File> savedMedia;
}
