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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.share),
              onPressed: () => Share.shareXFiles([XFile(imagePath)],
                  sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100)),
            ),
          ],
        ),
        body: PhotoView(imageProvider: FileImage(File(imagePath))),
        floatingActionButton: fromSave
            ? null
            : FloatingActionButton(
                tooltip: 'Save to gallery',
                onPressed: () => SaveImage.save(
                  context: context,
                  imagePath: imagePath,
                ),
                child: const Icon(Icons.file_download),
              ),
      );
}
