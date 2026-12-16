import 'dart:io';

import 'package:flutter/material.dart';
import 'package:wa_status_saver/data/media_type.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/delete_confirmation.dart';
import 'package:wa_status_saver/ui/viewphotos.dart';
import 'package:wa_status_saver/utils/video_play.dart';
import 'package:wa_status_saver/utils/video_thumbnail_cache.dart';
import 'package:wa_status_saver/view_models/status_view_model.dart';

class SavedStatusPage extends StatelessWidget {
  const SavedStatusPage({super.key, required this.viewModel});

  final StatusViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final files = viewModel.savedMedia;
          if (files.isEmpty) {
            return const Center(child: Text('No saved media found.'));
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 300) {
                viewModel.loadMoreSavedMedia();
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: viewModel.load,
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: files.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final file = files[index];
                  return _SavedMediaTile(
                      file: file, onDeleted: () => viewModel.delete(file));
                },
              ),
            ),
          );
        },
      );
}

class _SavedMediaTile extends StatelessWidget {
  const _SavedMediaTile({required this.file, required this.onDeleted});

  final File file;
  final Future<bool> Function() onDeleted;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: FutureBuilder<MediaType>(
          future: MediaTypeDetector.forFile(file),
          builder: (context, mediaType) {
            if (mediaType.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            return mediaType.data == MediaType.video
                ? FutureBuilder<File?>(
                    future: VideoThumbnailCache.forVideo(file),
                    builder: (context, thumbnail) => _tile(
                      context,
                      thumbnail.data == null
                          ? const AssetImage('assets/images/video_loader.gif')
                          : FileImage(thumbnail.data!) as ImageProvider,
                      const Icon(Icons.play_circle_fill,
                          color: Colors.white, size: 54),
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => PlayStatus(file.path)),
                      ),
                    ),
                  )
                : _tile(
                    context,
                    FileImage(file),
                    const SizedBox.shrink(),
                    () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              ViewPhotos(file.path, fromSave: true)),
                    ),
                  );
          },
        ),
      );

  Widget _tile(
    BuildContext context,
    ImageProvider image,
    Widget overlay,
    VoidCallback onTap,
  ) =>
      Material(
        child: Ink.image(
          image: image,
          fit: BoxFit.cover,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                overlay,
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: IconButton(
                    color: Colors.red,
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      if (!await confirmDeletion(context)) return;
                      final deleted = await onDeleted();
                      if (context.mounted && deleted) {
                        showSnack(context, 'Saved file has been deleted');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
