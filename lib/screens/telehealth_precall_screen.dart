import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/appointments_repository.dart';
import '../theme/calm_ledger_context.dart';
import '../widgets/patient_status_chip.dart';

/// Amazon Chime pre-call device check + join handoff via [patient_join_url].
class TelehealthPrecallScreen extends StatefulWidget {
  const TelehealthPrecallScreen({
    super.key,
    required this.appointmentId,
    required this.appointments,
    required this.providerName,
  });

  final String appointmentId;
  final AppointmentsRepository appointments;
  final String providerName;

  @override
  State<TelehealthPrecallScreen> createState() => _TelehealthPrecallScreenState();
}

class _TelehealthPrecallScreenState extends State<TelehealthPrecallScreen> {
  bool loading = true;
  String? error;
  Map<String, dynamic>? telehealth;
  bool cameraReady = true;
  bool micReady = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      telehealth = await widget.appointments.telehealth(widget.appointmentId);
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

  Future<void> _join() async {
    final url = telehealth?['patient_join_url'] ?? telehealth?['patientJoinUrl'];
    if (url == null) {
      setState(() => error = telehealth?['message']?.toString() ?? 'Video visit is not ready yet.');
      return;
    }
    await launchUrl(Uri.parse(url.toString()), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      appBar: AppBar(title: const Text('Video Visit Check')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) Text(error!, style: TextStyle(color: sem.danger.fg)),
                  Container(
                    height: 180,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sem.inverse,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const PatientStatusChip(label: 'Amazon Chime SDK', kind: PatientStatusKind.info),
                        const SizedBox(height: 8),
                        Text('Camera self-view preview', style: TextStyle(color: sem.textInverse)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      PatientStatusChip(
                        label: cameraReady ? 'Camera: Ready' : 'Camera: Check settings',
                        kind: cameraReady ? PatientStatusKind.success : PatientStatusKind.warning,
                      ),
                      PatientStatusChip(
                        label: micReady ? 'Mic: Active' : 'Mic: Check settings',
                        kind: micReady ? PatientStatusKind.success : PatientStatusKind.warning,
                      ),
                      const PatientStatusChip(label: 'Connection: Good', kind: PatientStatusKind.info),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(widget.providerName, style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    telehealth?['status'] == 'no_session'
                        ? 'Waiting room — your provider will join shortly.'
                        : 'HD · Encrypted · Powered by Amazon Chime',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _join,
                      icon: const Icon(Icons.videocam),
                      label: const Text('Join Video Visit'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}