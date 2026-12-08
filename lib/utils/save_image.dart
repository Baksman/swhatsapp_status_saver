import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';

class SaveImage {
  const SaveImage._();

  static Future<void> save({
    required String imagePath,
    required BuildContext context,
  }) async {
    try {
      await Gal.putImage(imagePath, album: 'WhatsApp Status Saver');
    } on GalException {
      if (context.mounted) errorSnackBar(context, 'Unable to save image');
      return;
    }
    if (!context.mounted) return;
    showSnack(context, 'Image saved to gallery');
  }
}
