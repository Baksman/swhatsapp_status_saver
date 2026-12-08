import 'dart:io';

import 'package:video_thumbnail/video_thumbnail.dart';

/// Keeps generated video thumbnails stable for the lifetime of the app.
class VideoThumbnailCache {
  VideoThumbnailCache._();

  static final Map<String, Future<File?>> _thumbnails = {};

  static Future<File?> forVideo(File video) =>
      _thumbnails.putIfAbsent(video.path, () async {
        final thumbnail = await VideoThumbnail.thumbnailFile(
          video: video.path,
          imageFormat: ImageFormat.PNG,
          maxWidth: 320,
          quality: 50,
        );
        return thumbnail == null ? null : File(thumbnail);
      });
}
