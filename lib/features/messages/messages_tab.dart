import 'package:flutter/material.dart';

import '../../api/messages_repository.dart';
import '../../navigation/app_page_route.dart';
import '../../screens/message_thread_screen.dart';
import '../../session/portal_session.dart';
import '../../widgets/async_state.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({
    super.key,
    required this.messages,
    required this.session,
    required this.onUnreadChanged,
  });

  final MessagesRepository messages;
  final PortalSession session;
  final VoidCallback onUnreadChanged;

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> threads = [];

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
      threads = await widget.messages.list();
      widget.onUnreadChanged();
      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Messages', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'For emergencies call 911. Care team replies are typically within 1–2 business days.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? PortalErrorView(message: error!, onRetry: _load)
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: threads.isEmpty
                          ? ListView(children: const [SizedBox(height: 80), Center(child: Text('No messages yet.'))])
                          : ListView.separated(
                              itemCount: threads.length,
                              separatorBuilder: (_, _) => const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final row = threads[i];
                                final unread = row['read'] == false || row['unread'] == true;
                                final id = (row['id'] ?? row['threadId']).toString();
                                return ListTile(
                                  leading: unread
                                      ? const Icon(Icons.mark_chat_unread_outlined)
                                      : const Icon(Icons.chat_bubble_outline),
                                  title: Text((row['subject'] ?? 'Care team message').toString()),
                                  subtitle: Text((row['preview'] ?? row['body'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  onTap: () async {
                                    await AppPageRoute.push(
                                      context,
                                      MessageThreadScreen(
                                        threadId: id,
                                        messages: widget.messages,
                                        clinicName: widget.session.clinicName,
                                      ),
                                    );
                                    _load();
                                  },
                                );
                              },
                            ),
                    ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await widget.messages.send(
                  subject: 'Message for my care team',
                  body: 'Hello care team, I have a question about my care.',
                );
                _load();
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('New message'),
            ),
          ),
        ),
      ],
    );
  }
}