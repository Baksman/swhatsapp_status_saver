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
              tooltip: 'Send message',
              icon: const Icon(Icons.near_me, size: 25),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SendMessageScreen()),
              ),
            ),
          ],
          bottom: const TabBar(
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
