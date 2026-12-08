import 'package:flutter/material.dart';
import 'package:wa_status_saver/ui/image_screen.dart';
import 'package:wa_status_saver/ui/savedpage.dart';
import 'package:wa_status_saver/ui/video_screen.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  @override
  Widget build(BuildContext context) {
    return const TabBarView(
      children: [ImageScreen(), VideoScreen(), SavedStatusPage()],
    );
  }
}
