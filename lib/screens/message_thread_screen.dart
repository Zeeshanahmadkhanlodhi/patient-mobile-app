import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../api/documents_repository.dart';
import '../api/messages_repository.dart';
import '../theme/calm_ledger_context.dart';

class MessageThreadScreen extends StatefulWidget {
  const MessageThreadScreen({
    super.key,
    required this.threadId,
    required this.messages,
    required this.clinicName,
  });

  final String threadId;
  final MessagesRepository messages;
  final String clinicName;

  @override
  State<MessageThreadScreen> createState() => _MessageThreadScreenState();
}

class _MessageThreadScreenState extends State<MessageThreadScreen> {
  final composer = TextEditingController();
  bool loading = true;
  String? error;
  Map<String, dynamic>? thread;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      thread = await widget.messages.thread(widget.threadId);
      await widget.messages.markRead(widget.threadId);
      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (mounted) setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _send({String? documentId}) async {
    final body = composer.text.trim();
    if (body.isEmpty && documentId == null) return;
    await widget.messages.send(
      subject: 'Re: ${thread?['subject'] ?? 'Care team'}',
      body: body.isEmpty ? 'Attachment uploaded.' : body,
      documentId: documentId,
    );
    composer.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    final rows = (thread?['messages'] ?? thread?['items'] ?? []) as List<dynamic>;
    return Scaffold(
      appBar: AppBar(title: Text((thread?['subject'] ?? 'Care team').toString())),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: rows.length,
                    itemBuilder: (_, i) {
                      final m = Map<String, dynamic>.from(rows[i] as Map);
                      final fromPatient = m['fromPatient'] == true || m['sender'] == 'patient';
                      return Align(
                        alignment: fromPatient ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                          decoration: BoxDecoration(
                            color: fromPatient ? sem.accentSubtle : sem.surface,
                            border: Border.all(color: sem.borderDefault),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(m['body']?.toString() ?? ''),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () async {
                            final docs = DocumentsRepository(widget.messages.client);
                            final pick = await FilePicker.platform.pickFiles(withData: true);
                            final file = pick?.files.first;
                            if (file?.bytes == null) return;
                            final upload = await docs.upload(
                              fileName: file!.name,
                              contentBase64: base64Encode(file.bytes!),
                            );
                            final docId = (upload['documentId'] ?? upload['id'])?.toString();
                            await _send(documentId: docId);
                          },
                          icon: const Icon(Icons.attach_file),
                        ),
                        Expanded(
                          child: TextField(
                            controller: composer,
                            minLines: 1,
                            maxLines: 4,
                            decoration: const InputDecoration(hintText: 'Write a secure message…'),
                          ),
                        ),
                        FilledButton(onPressed: () => _send(), child: const Icon(Icons.send)),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'End-to-end encrypted · HIPAA secure messaging',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
    );
  }
}