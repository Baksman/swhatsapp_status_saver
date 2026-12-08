import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:wa_status_saver/data/imported_media_directory.dart';

/// Imports media explicitly selected by the user into app-owned storage.
class MediaImporter {
  MediaImporter({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<int> importFromPhotoLibrary() async {
    final selectedMedia = await _picker.pickMultipleMedia();
    if (selectedMedia.isEmpty) return 0;

    final destination = await importedMediaDirectory();
    for (final media in selectedMedia) {
      final extension = _extensionFor(media);
      final filename =
          'status_${DateTime.now().microsecondsSinceEpoch}_${media.name.hashCode}$extension';
      await File(media.path).copy('${destination.path}/$filename');
    }
    return selectedMedia.length;
  }

  String _extensionFor(XFile media) {
    final period = media.name.lastIndexOf('.');
    return period == -1 ? '' : media.name.substring(period);
  }
}
