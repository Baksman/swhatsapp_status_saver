import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wa_status_saver/ui/dashboard.dart';
import 'package:wa_status_saver/ui/send_message.dart';
import 'package:wa_status_saver/view_models/status_view_model.dart';

class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  late final StatusViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = StatusViewModel()..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('whatsapp://');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _importMedia() async {
    try {
      final count = await _viewModel.importFromPhotoLibrary();
      if (!mounted || count == 0) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count item${count == 1 ? '' : 's'} imported')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to import selected media.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: IconButton(
            tooltip: 'Open WhatsApp',
            onPressed: _openWhatsApp,
            icon: Image.asset('assets/images/whatsapp.png',
                height: 30, width: 30),
          ),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              tooltip: 'Import photos or videos',
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: _importMedia,
            ),
            IconButton(
              tooltip: 'Send message',
              icon: const Icon(Icons.near_me, size: 25),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SendMessageScreen()),
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'IMAGES'),
              Tab(text: 'VIDEOS'),
              Tab(text: 'SAVED'),
            ],
          ),
        ),
        body: Dashboard(viewModel: _viewModel),
      ),
    );
  }
}
