import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:wa_status_saver/data/status_repository.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/not_intsalled_screen.dart';
import 'package:wa_status_saver/utils/video_play.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});
  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final _repository = StatusRepository();
  late Future<List<File>> _videos;

  @override
  void initState() {
    super.initState();
    _videos = _repository.videos();
  }

  Future<void> _reload() async => setState(() => _videos = _repository.videos());

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _repository.hasStatusDirectory(),
        builder: (context, directory) {
          if (directory.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (directory.data != true) return const WhatsappNotInstalled();
          return FutureBuilder<List<File>>(
            future: _videos,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final videos = snapshot.data ?? const <File>[];
              if (videos.isEmpty) return const Center(child: Text('No videos found.'));
              return RefreshIndicator(
                onRefresh: _reload,
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: videos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) => _VideoTile(file: videos[index]),
                ),
              );
            },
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
        child: FutureBuilder<String?>(
          future: VideoThumbnail.thumbnailFile(video: file.path, imageFormat: ImageFormat.PNG),
          builder: (context, snapshot) => Material(
            child: Ink.image(
              image: snapshot.data == null
                  ? const AssetImage('assets/images/video_loader.gif')
                  : FileImage(File(snapshot.data!)) as ImageProvider,
              fit: BoxFit.cover,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => PlayStatus(file.path)),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.play_circle_fill, color: Colors.white, size: 54),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: IconButton(
                        color: Colors.white,
                        tooltip: 'Save',
                        icon: const Icon(Icons.file_download),
                        onPressed: () async {
                          try {
                            await Gal.putVideo(file.path, album: 'WhatsApp Status Saver');
                            if (context.mounted) showSnack(context, 'Video saved to gallery');
                          } on GalException {
                            if (context.mounted) errorSnackBar(context, 'Unable to save video');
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
