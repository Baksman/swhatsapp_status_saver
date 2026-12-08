import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:video_player/video_player.dart';
import 'package:wa_status_saver/ui/flush_bar_widget.dart';

class PlayStatus extends StatefulWidget {
  const PlayStatus(this.videoFile, {super.key});
  final String videoFile;

  @override
  State<PlayStatus> createState() => _PlayStatusState();
}

class _PlayStatusState extends State<PlayStatus> {
  late final VideoPlayerController _controller;

  Future<void> _saveVideo() async {
    try {
      await Gal.putVideo(widget.videoFile, album: 'WhatsApp Status Saver');
      if (mounted) showSnack(context, 'Video saved to gallery');
    } on GalException {
      if (mounted) errorSnackBar(context, 'Unable to save video');
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoFile))
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.play();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: _controller.value.isInitialized
              ? AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                )
              : const CircularProgressIndicator(),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Save to gallery',
          onPressed: _saveVideo,
          child: const Icon(Icons.file_download),
        ),
      );
}
