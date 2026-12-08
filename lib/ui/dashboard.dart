import 'package:flutter/material.dart';
import 'package:wa_status_saver/ui/image_screen.dart';
import 'package:wa_status_saver/ui/savedpage.dart';
import 'package:wa_status_saver/ui/video_screen.dart';
import 'package:wa_status_saver/view_models/status_view_model.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.viewModel});

  final StatusViewModel viewModel;
  @override
  @override
  Widget build(BuildContext context) {
    return TabBarView(
      children: [
        ImageScreen(viewModel: viewModel),
        VideoScreen(viewModel: viewModel),
        SavedStatusPage(viewModel: viewModel),
      ],
    );
  }
}
