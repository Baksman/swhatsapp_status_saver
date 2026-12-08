import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wa_status_saver/utils/save_image.dart';

class ViewPhotos extends StatelessWidget {
  const ViewPhotos(this.imagePath, {super.key, this.fromSave = false});

  final String imagePath;
  final bool fromSave;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: PhotoView(imageProvider: FileImage(File(imagePath))),
        floatingActionButton: fromSave
            ? null
            : FloatingActionButton(
                onPressed: () => _showActions(context),
                child: const Icon(Icons.more_vert),
              ),
      );

  Future<void> _showActions(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Save to gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                SaveImage.save(context: context, imagePath: imagePath);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(sheetContext);
                Share.shareXFiles([XFile(imagePath)]);
              },
            ),
          ],
        ),
      ),
    );
  }
}
