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

  Future<List<File>> images() async => _mediaFiles(
        await _statusDirectories(),
        type: MediaType.image,
      );

  Future<List<File>> videos() async => _mediaFiles(
        await _statusDirectories(),
        type: MediaType.video,
      );

  Future<List<File>> savedMedia() async => _mediaFiles(
        await _savedDirectories(),
        types: const [MediaType.image, MediaType.video],
      );

  Future<bool> hasStatusDirectory() async =>
      Platform.isIOS ||
      (await _firstExistingDirectory([_scopedDirectory, _legacyDirectory])) !=
          null;

  Future<List<String>> _statusDirectories() async => Platform.isIOS
      ? [(await importedMediaDirectory()).path]
      : [_scopedDirectory, _legacyDirectory];

  Future<List<String>> _savedDirectories() async => Platform.isIOS
      ? [(await importedMediaDirectory()).path]
      : [_picturesDirectory, _moviesDirectory];

  Future<List<File>> _mediaFiles(
    List<String> paths, {
    MediaType? type,
    List<MediaType>? types,
  }) async {
    assert(type != null || types != null);
    final candidates = <File>[];
    for (final path in paths) {
      final directory = Directory(path);
      if (!await directory.exists()) continue;
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File) candidates.add(entity);
      }
    }
    final allowedTypes = types ?? [type!];
    final typedFiles = await Future.wait(
      candidates.map(
        (file) async =>
            (file: file, type: await MediaTypeDetector.forFile(file)),
      ),
    );
    final files = typedFiles
        .where((entry) => allowedTypes.contains(entry.type))
        .map((entry) => entry.file)
        .toList();
    final datedFiles = await Future.wait(
      files.map(
        (file) async => (file: file, modified: await file.lastModified()),
      ),
    );
    datedFiles.sort((a, b) => b.modified.compareTo(a.modified));
    return datedFiles.map((entry) => entry.file).toList(growable: false);
  }

  Future<Directory?> _firstExistingDirectory(List<String> paths) async {
    for (final path in paths) {
      final directory = Directory(path);
      if (await directory.exists()) return directory;
    }
    return null;
  }
}
