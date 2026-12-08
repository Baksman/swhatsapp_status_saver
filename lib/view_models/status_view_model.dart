import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:wa_status_saver/data/media_importer.dart';
import 'package:wa_status_saver/data/status_repository.dart';

/// Presentation state and actions for the status-media tabs.
class StatusViewModel extends ChangeNotifier {
  StatusViewModel({StatusRepository? repository, MediaImporter? mediaImporter})
      : _repository = repository ?? StatusRepository(),
        _mediaImporter = mediaImporter ?? MediaImporter();

  final StatusRepository _repository;
  final MediaImporter _mediaImporter;

  List<File> _images = const [];
  List<File> _videos = const [];
  List<File> _savedMedia = const [];
  bool _isLoading = true;
  bool _hasStatusDirectory = true;
  Object? _error;

  List<File> get images => List.unmodifiable(_images);
  List<File> get videos => List.unmodifiable(_videos);
  List<File> get savedMedia => List.unmodifiable(_savedMedia);
  bool get isLoading => _isLoading;
  bool get hasStatusDirectory => _hasStatusDirectory;
  Object? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.hasStatusDirectory(),
        _repository.images(),
        _repository.videos(),
        _repository.savedMedia(),
      ]);
      _hasStatusDirectory = results[0] as bool;
      _images = results[1] as List<File>;
      _videos = results[2] as List<File>;
      _savedMedia = results[3] as List<File>;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> delete(File file) async {
    await file.delete();
    await load();
  }

  Future<int> importFromPhotoLibrary() async {
    final count = await _mediaImporter.importFromPhotoLibrary();
    if (count > 0) await load();
    return count;
  }
}
