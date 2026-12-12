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
  static const _pageSize = 60;

  List<File> _allImages = const [];
  List<File> _allVideos = const [];
  List<File> _allSavedMedia = const [];
  int _imageCount = _pageSize;
  int _videoCount = _pageSize;
  int _savedMediaCount = _pageSize;
  bool _isLoading = true;
  bool _hasStatusDirectory = true;
  Object? _error;

  List<File> get images => List.unmodifiable(_allImages.take(_imageCount));
  List<File> get videos => List.unmodifiable(_allVideos.take(_videoCount));
  List<File> get savedMedia =>
      List.unmodifiable(_allSavedMedia.take(_savedMediaCount));
  bool get hasMoreImages => _imageCount < _allImages.length;
  bool get hasMoreVideos => _videoCount < _allVideos.length;
  bool get hasMoreSavedMedia => _savedMediaCount < _allSavedMedia.length;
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
      _allImages = results[1] as List<File>;
      _allVideos = results[2] as List<File>;
      _allSavedMedia = results[3] as List<File>;
      _imageCount = _pageSize;
      _videoCount = _pageSize;
      _savedMediaCount = _pageSize;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> delete(File file) async {
    try {
      await file.delete();
    } catch (error) {
      _error = error;
      notifyListeners();
      return;
    }
    await load();
  }

  void loadMoreImages() => _loadMore(
        hasMore: hasMoreImages,
        updateCount: () => _imageCount += _pageSize,
      );

  void loadMoreVideos() => _loadMore(
        hasMore: hasMoreVideos,
        updateCount: () => _videoCount += _pageSize,
      );

  void loadMoreSavedMedia() => _loadMore(
        hasMore: hasMoreSavedMedia,
        updateCount: () => _savedMediaCount += _pageSize,
      );

  void _loadMore({required bool hasMore, required VoidCallback updateCount}) {
    if (!hasMore || _isLoading) return;
    updateCount();
    notifyListeners();
  }

  Future<int> importFromPhotoLibrary() async {
    final count = await _mediaImporter.importFromPhotoLibrary();
    if (count > 0) await load();
    return count;
  }
}
