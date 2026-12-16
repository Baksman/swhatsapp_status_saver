import 'dart:io';

import 'package:flutter/material.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';
import 'package:wa_status_saver/ui/delete_confirmation.dart';
import 'package:wa_status_saver/ui/not_intsalled_screen.dart';
import 'package:wa_status_saver/ui/viewphotos.dart';
import 'package:wa_status_saver/utils/save_image.dart';

import 'package:wa_status_saver/view_models/status_view_model.dart';

class ImageScreen extends StatelessWidget {
  const ImageScreen({super.key, required this.viewModel});

  final StatusViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!viewModel.hasStatusDirectory) {
          return const WhatsappNotInstalled();
        }
        if (viewModel.error != null) {
          return _ErrorState(onRetry: viewModel.load);
        }
        final images = viewModel.images;
        if (images.isEmpty) {
          return const _EmptyState(message: 'No images found.');
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 300) {
              viewModel.loadMoreImages();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: viewModel.load,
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
                    if (!await confirmDeletion(context)) return;
                    final deleted = await viewModel.delete(file);
                    if (context.mounted && deleted) {
                      showSnack(context, 'Image has been deleted');
                    }
                  },
                );
              },
            ),
          ),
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
                    color: Colors.red,
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete),
                    onPressed: onDelete,
                  ),
                  IconButton(
                    color: Colors.blue,
                    tooltip: 'Save',
                    icon: const Icon(Icons.file_download),
                    onPressed: () =>
                        SaveImage.save(context: context, imagePath: file.path),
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
