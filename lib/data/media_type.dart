import 'dart:io';
import 'dart:typed_data';

enum MediaType { image, video, unknown }

/// Detects media from file signatures instead of trusting a filename extension.
class MediaTypeDetector {
  MediaTypeDetector._();

  static final Map<String, Future<MediaType>> _cache = {};

  static Future<MediaType> forFile(File file) =>
      _cache.putIfAbsent(file.path, () => _detect(file));

  static Future<MediaType> _detect(File file) async {
    try {
      final bytes = await file.openRead(0, 16).fold<BytesBuilder>(
            BytesBuilder(copy: false),
            (builder, chunk) => builder..add(chunk),
          );
      final header = bytes.toBytes();
      if (_startsWith(header, const [0xFF, 0xD8, 0xFF]) ||
          _startsWith(header, const [0x89, 0x50, 0x4E, 0x47]) ||
          _startsWith(header, const [0x47, 0x49, 0x46, 0x38])) {
        return MediaType.image;
      }
      if (_startsWith(header, const [0x1A, 0x45, 0xDF, 0xA3]) ||
          (header.length >= 8 &&
              String.fromCharCodes(header.sublist(4, 8)) == 'ftyp')) {
        return MediaType.video;
      }
    } on FileSystemException {
      // A file may disappear while the directory is being scanned.
    }
    return MediaType.unknown;
  }

  static bool _startsWith(Uint8List value, List<int> prefix) {
    if (value.length < prefix.length) return false;
    for (var index = 0; index < prefix.length; index++) {
      if (value[index] != prefix[index]) return false;
    }
    return true;
  }
}
