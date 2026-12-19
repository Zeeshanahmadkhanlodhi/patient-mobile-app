import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../api/documents_repository.dart';
import '../../api/records_repository.dart';
import '../../session/portal_session.dart';
import '../../widgets/lab_range_bar.dart';
import '../../widgets/async_state.dart';

class RecordsTab extends StatefulWidget {
  const RecordsTab({super.key, required this.session, required this.records});

  final PortalSession session;
  final RecordsRepository records;

  @override
  State<RecordsTab> createState() => _RecordsTabState();
}

class _RecordsTabState extends State<RecordsTab> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final DocumentsRepository docs;
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> labs = [];
  List<Map<String, dynamic>> summaries = [];
  List<Map<String, dynamic>> refills = [];
  List<Map<String, dynamic>> documents = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    docs = DocumentsRepository(widget.records.client);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        widget.records.labResults(),
        widget.records.visitSummaries(),
        widget.records.refillRequests(),
        docs.list(),
      ]);
      labs = List<Map<String, dynamic>>.from(results[0] as List);
      summaries = List<Map<String, dynamic>>.from(results[1] as List);
      refills = List<Map<String, dynamic>>.from(results[2] as List);
      documents = List<Map<String, dynamic>>.from(results[3] as List);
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
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Records', style: Theme.of(context).textTheme.headlineMedium),
          ),
        ),
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Labs'),
            Tab(text: 'Summaries'),
            Tab(text: 'Medications'),
            Tab(text: 'Share'),
          ],
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? PortalErrorView(message: error!, onRetry: _load)
                  : TabBarView(
                      controller: _tabs,
                      children: [
                        _LabsList(labs: labs),
                        _SummaryList(summaries: summaries),
                        _RefillPanel(records: widget.records, refills: refills, onDone: _load),
                        _SharePanel(records: widget.records, documents: documents, docs: docs, onDone: _load),
                      ],
                    ),
        ),
      ],
    );
  }
}

class _LabsList extends StatelessWidget {
  const _LabsList({required this.labs});
  final List<Map<String, dynamic>> labs;

  @override
  Widget build(BuildContext context) {
    if (labs.isEmpty) {
      return const Center(child: Text('No lab results yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: labs.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: LabRangeBar(data: LabResultData.fromJson(labs[i])),
      ),
    );
  }
}

class _SummaryList extends StatelessWidget {
  const _SummaryList({required this.summaries});
  final List<Map<String, dynamic>> summaries;

  @override
  Widget build(BuildContext context) {
    if (summaries.isEmpty) return const Center(child: Text('No visit summaries yet.'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: summaries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final s = summaries[i];
        final shared = s['noteSharedWithPatient'] != false;
        return Card(
          child: ListTile(
            title: Text((s['visitDate'] ?? s['date'] ?? 'Visit').toString()),
            subtitle: Text(
              shared ? (s['plan'] ?? s['assessment'] ?? 'Visit summary').toString() : 'Your provider is finalizing this summary.',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }
}

class _RefillPanel extends StatefulWidget {
  const _RefillPanel({required this.records, required this.refills, required this.onDone});
  final RecordsRepository records;
  final List<Map<String, dynamic>> refills;
  final Future<void> Function() onDone;

  @override
  State<_RefillPanel> createState() => _RefillPanelState();
}

class _RefillPanelState extends State<_RefillPanel> {
  final note = TextEditingController();
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final meds = widget.refills;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (meds.isEmpty) const Text('No active prescriptions on file.'),
        for (final med in meds)
          Card(
            child: ListTile(
              title: Text((med['medicationName'] ?? med['name'] ?? 'Medication').toString()),
              subtitle: Text((med['sig'] ?? med['instructions'] ?? '').toString()),
              trailing: FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        try {
                          final id = (med['prescriptionId'] ?? med['id']).toString();
                          await widget.records.requestRefill(id, note: note.text);
                          await widget.onDone();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Refill request queued for your care team.')),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      },
                child: const Text('Request Refill'),
              ),
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          controller: note,
          decoration: const InputDecoration(labelText: 'Optional note to pharmacy team'),
          minLines: 1,
          maxLines: 3,
        ),
      ],
    );
  }
}

class _SharePanel extends StatelessWidget {
  const _SharePanel({
    required this.records,
    required this.documents,
    required this.docs,
    required this.onDone,
  });

  final RecordsRepository records;
  final List<Map<String, dynamic>> documents;
  final DocumentsRepository docs;
  final Future<void> Function() onDone;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton(
          onPressed: () async {
            final result = await records.chartShare(ttlHours: 72, maxAccesses: 5);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Share link created: ${result['sharePath'] ?? result['grantId'] ?? 'OK'}')),
              );
            }
          },
          child: const Text('Share temporary chart link'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () async {
            await records.exportSummary();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Records export requested.')));
            }
          },
          child: const Text('Download summary (JSON)'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () async {
            await records.fhirBundle();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('FHIR bundle ready.')));
            }
          },
          child: const Text('Download FHIR bundle'),
        ),
        const SizedBox(height: 20),
        Text('Documents', style: Theme.of(context).textTheme.titleMedium),
        for (final doc in documents)
          ListTile(
            title: Text((doc['fileName'] ?? doc['name'] ?? 'Document').toString()),
          ),
        FilledButton.icon(
          onPressed: () async {
            final pick = await FilePicker.platform.pickFiles(withData: true);
            final file = pick?.files.first;
            if (file == null || file.bytes == null) return;
            await docs.upload(
              fileName: file.name,
              contentBase64: base64Encode(file.bytes!),
            );
            await onDone();
          },
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload document'),
        ),
      ],
    );
  }
}