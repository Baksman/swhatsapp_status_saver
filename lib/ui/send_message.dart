import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:url_launcher/url_launcher.dart';

class SendMessageScreen extends StatefulWidget {
  const SendMessageScreen({super.key});
  @override
  State<SendMessageScreen> createState() => _SendMessageScreenState();
}

class _SendMessageScreenState extends State<SendMessageScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _phoneNumber;
  String _message = '';

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final phone = _phoneNumber?.replaceAll('+', '');
    if (phone == null || phone.isEmpty) return;
    final uri = Uri.https('wa.me', '/$phone', {'text': _message});
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('WhatsApp is not available on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Send WhatsApp message'),
          backgroundColor: Colors.teal,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Send a WhatsApp message without saving the phone number.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                InternationalPhoneNumberInput(
                  initialValue: PhoneNumber(isoCode: 'NG'),
                  onInputChanged: (number) => _phoneNumber = number.phoneNumber,
                  selectorConfig: const SelectorConfig(
                      selectorType: PhoneInputSelectorType.DIALOG),
                  inputDecoration:
                      const InputDecoration(labelText: 'Phone number'),
                  validator: (value) =>
                      (value == null || value.trim().length < 8)
                          ? 'Enter a valid phone number'
                          : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) => _message = value?.trim() ?? '',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a message'
                      : null,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _send,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text(
                    'Send on WhatsApp',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
