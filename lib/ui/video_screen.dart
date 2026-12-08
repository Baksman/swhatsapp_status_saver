import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/not_intsalled_screen.dart';
import 'package:wa_status_saver/utils/video_play.dart';
import 'package:wa_status_saver/utils/video_thumbnail_cache.dart';

import 'package:wa_status_saver/view_models/status_view_model.dart';

class VideoScreen extends StatelessWidget {
  const VideoScreen({super.key, required this.viewModel});

  final StatusViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!viewModel.hasStatusDirectory) {
            return const WhatsappNotInstalled();
          }
          final videos = viewModel.videos;
          if (videos.isEmpty) {
            return const Center(child: Text('No videos found.'));
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 300) {
                viewModel.loadMoreVideos();
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: viewModel.load,
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: videos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) =>
                    _VideoTile(file: videos[index]),
              ),
            ),
          );
        },
      );
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.file});
  final File file;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: FutureBuilder<File?>(
          future: VideoThumbnailCache.forVideo(file),
          builder: (context, snapshot) => Material(
            child: Ink.image(
              image: snapshot.data == null
                  ? const AssetImage('assets/images/video_loader.gif')
                  : FileImage(snapshot.data!) as ImageProvider,
              fit: BoxFit.cover,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PlayStatus(file.path)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.play_circle_fill,
                        color: Colors.white, size: 54),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: IconButton(
                        color: Colors.white,
                        tooltip: 'Save',
                        icon: const Icon(Icons.file_download),
                        onPressed: () async {
                          try {
                            await Gal.putVideo(file.path,
                                album: 'WhatsApp Status Saver');
                            if (context.mounted) {
                              showSnack(context, 'Video saved to gallery');
                            }
                          } on GalException {
                            if (context.mounted) {
                              errorSnackBar(context, 'Unable to save video');
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
