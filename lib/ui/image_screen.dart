import 'dart:io';

import 'package:flutter/material.dart';
import 'package:wa_status_saver/data/status_repository.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/not_intsalled_screen.dart';
import 'package:wa_status_saver/ui/viewphotos.dart';
import 'package:wa_status_saver/utils/save_image.dart';

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key});

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final _repository = StatusRepository();
  late Future<List<File>> _images;

  @override
  void initState() {
    super.initState();
    _images = _repository.images();
  }

  Future<void> _reload() async => setState(() => _images = _repository.images());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _repository.hasStatusDirectory(),
      builder: (context, directory) {
        if (directory.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (directory.data != true) return const WhatsappNotInstalled();
        return FutureBuilder<List<File>>(
          future: _images,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) return _ErrorState(onRetry: _reload);
            final images = snapshot.data ?? const <File>[];
            if (images.isEmpty) return const _EmptyState(message: 'No images found.');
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
                  return _ImageTile(
                    file: file,
                    onDelete: () async {
                      await file.delete();
                      if (context.mounted) {
                        errorSnackBar(context, 'Image has been deleted');
                        _reload();
                      }
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({required this.file, required this.onDelete});

  final File file;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Material(
        child: Ink.image(
          image: FileImage(file),
          fit: BoxFit.cover,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ViewPhotos(file.path)),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    color: Colors.white,
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete),
                    onPressed: onDelete,
                  ),
                  IconButton(
                    color: Colors.white,
                    tooltip: 'Save',
                    icon: const Icon(Icons.file_download),
                    onPressed: () => saveImage(context: context, imagePath: file.path),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      );
}
