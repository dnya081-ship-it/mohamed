import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/primary_button.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _image = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reasonRequired)),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<WorkspaceProvider>().createAnnouncement(
            creator: user,
            title: _title.text,
            content: _body.text,
            imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createAnnouncementTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.announcementTitleLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _body,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.announcementBodyLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _image,
            decoration: InputDecoration(labelText: l10n.attachImageOptional),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.publishAnnouncement,
            onPressed: _busy ? null : _publish,
            isLoading: _busy,
          ),
        ],
      ),
    );
  }
}
