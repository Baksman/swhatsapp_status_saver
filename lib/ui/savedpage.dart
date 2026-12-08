import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:wa_status_saver/data/status_repository.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/viewphotos.dart';
import 'package:wa_status_saver/utils/video_play.dart';

class SavedStatusPage extends StatefulWidget {
  const SavedStatusPage({super.key});

  @override
  State<SavedStatusPage> createState() => _SavedStatusPageState();
}

class _SavedStatusPageState extends State<SavedStatusPage> {
  final _repository = StatusRepository();
  late Future<List<File>> _images;

  @override
  void initState() {
    super.initState();
    _images = _repository.savedMedia();
  }

  Future<void> _reload() async => setState(() => _images = _repository.savedMedia());

  @override
  Widget build(BuildContext context) => FutureBuilder<List<File>>(
        future: _images,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final images = snapshot.data ?? const <File>[];
          if (images.isEmpty) return const Center(child: Text('No saved images found.'));
          return RefreshIndicator(
            onRefresh: _reload,
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: images.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final file = images[index];
                return _SavedMediaTile(file: file, onDeleted: _reload);
              },
            ),
          );
        },
      );
}

class _SavedMediaTile extends StatelessWidget {
  const _SavedMediaTile({required this.file, required this.onDeleted});

  final File file;
  final Future<void> Function() onDeleted;

  bool get _isVideo => const ['.mp4', '.mov', '.mkv']
      .any((extension) => file.path.toLowerCase().endsWith(extension));

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _isVideo
            ? FutureBuilder<String?>(
                future: VideoThumbnail.thumbnailFile(
                  video: file.path,
                  imageFormat: ImageFormat.PNG,
                ),
                builder: (context, thumbnail) => _tile(
                  context,
                  thumbnail.data == null
                      ? const AssetImage('assets/images/video_loader.gif')
                      : FileImage(File(thumbnail.data!)) as ImageProvider,
                  const Icon(Icons.play_circle_fill, color: Colors.white, size: 54),
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PlayStatus(file.path)),
                  ),
                ),
              )
            : _tile(
                context,
                FileImage(file),
                const SizedBox.shrink(),
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ViewPhotos(file.path, fromSave: true)),
                ),
              ),
      );

  Widget _tile(
    BuildContext context,
    ImageProvider image,
    Widget overlay,
    VoidCallback onTap,
  ) => Material(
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
                    color: Colors.white,
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await file.delete();
                      if (context.mounted) {
                        errorSnackBar(context, 'Saved file has been deleted');
                        onDeleted();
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
