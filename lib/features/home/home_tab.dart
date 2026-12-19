import 'package:flutter/material.dart';
import '../../api/appointments_repository.dart';
import '../../api/billing_repository.dart';
import '../../api/messages_repository.dart';
import '../../api/records_repository.dart';
import '../../navigation/app_page_route.dart';
import '../../screens/telehealth_precall_screen.dart';
import '../../session/portal_session.dart';
import '../../theme/calm_ledger_context.dart';
import '../../theme/patient_calm_ledger_tokens.dart';
import '../../widgets/lab_range_bar.dart';
import '../../widgets/patient_status_chip.dart';
import '../../widgets/async_state.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.session,
    required this.appointments,
    required this.records,
    required this.messages,
    required this.billing,
    required this.onNavigate,
  });

  final PortalSession session;
  final AppointmentsRepository appointments;
  final RecordsRepository records;
  final MessagesRepository messages;
  final BillingRepository billing;
  final ValueChanged<int> onNavigate;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> visits = [];
  List<Map<String, dynamic>> labs = [];
  int balanceCents = 0;
  int unread = 0;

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
      final results = await Future.wait([
        widget.appointments.list(),
        widget.records.labResults(),
        widget.billing.statements(),
        widget.messages.list(),
      ]);
      visits = List<Map<String, dynamic>>.from(results[0] as List);
      labs = List<Map<String, dynamic>>.from(results[1] as List);
      final statements = List<Map<String, dynamic>>.from(results[2] as List);
      final messageRows = List<Map<String, dynamic>>.from(results[3] as List);
      balanceCents = 0;
      for (final s in statements) {
        final c = s['balanceCents'] ?? s['balance_cents'];
        if (c is num) balanceCents += c.toInt();
      }
      unread = messageRows.where((m) => m['read'] == false || m['unread'] == true).length;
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

  Map<String, dynamic>? get _nextVisit {
    if (visits.isEmpty) return null;
    visits.sort((a, b) => (a['startAt'] ?? a['start'] ?? '').toString().compareTo((b['startAt'] ?? b['start'] ?? '').toString()));
    return visits.first;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return ListView(
        padding: const EdgeInsets.all(PatientCalmLedgerSpacing.lg),
        children: const [
          ShimmerLine(height: 28),
          SizedBox(height: 12),
          ShimmerLine(height: 120),
        ],
      );
    }
    if (error != null) {
      return PortalErrorView(message: error!, onRetry: _load);
    }

    final sem = context.calmLedger;
    final name = widget.session.patientDisplayName.split(' ').first;
    final next = _nextVisit;
    final lab = labs.isNotEmpty ? LabResultData.fromJson(labs.first) : null;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text('Good afternoon, $name', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 20),
          if (next != null) _VisitCard(visit: next, appointments: widget.appointments),
          if (next == null)
            Card(
              child: ListTile(
                title: const Text('No upcoming visits'),
                subtitle: const Text('Book a visit when you need care.'),
                trailing: FilledButton(onPressed: () => widget.onNavigate(1), child: const Text('Book Visit')),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(1),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Book Visit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(2),
                  icon: const Icon(Icons.medication_outlined),
                  label: const Text('Refills'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(3),
                  icon: const Icon(Icons.chat_outlined),
                  label: Text(unread > 0 ? 'Messages ($unread)' : 'Message Team'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(4),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Pay Balance'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (lab != null) ...[
            Text('Recent lab result', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: sem.textSubtle)),
            const SizedBox(height: 8),
            LabRangeBar(data: lab),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(PatientCalmLedgerSpacing.cardPadding),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Balance due · InstaMed', style: Theme.of(context).textTheme.bodySmall),
                        Text(
                          _money(balanceCents),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: balanceCents > 0 ? () => widget.onNavigate(4) : null,
                    child: const Text('Pay Now'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit, required this.appointments});

  final Map<String, dynamic> visit;
  final AppointmentsRepository appointments;

  bool get isVideo {
    final t = (visit['visitType'] ?? visit['type'] ?? '').toString().toLowerCase();
    return t.contains('video') || t.contains('telehealth');
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    final provider = (visit['providerName'] ?? visit['provider'] ?? 'Your provider').toString();
    final when = (visit['startAt'] ?? visit['start'] ?? 'Upcoming').toString();
    final id = (visit['id'] ?? visit['appointmentId']).toString();

    return Card(
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: sem.info.solid, width: 4)),
          borderRadius: PatientCalmLedgerRadii.borderCardPatient,
        ),
        padding: const EdgeInsets.all(PatientCalmLedgerSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PatientStatusChip(
                  label: isVideo ? 'Video Visit' : 'Visit',
                  kind: PatientStatusKind.info,
                  icon: isVideo ? Icons.videocam_outlined : Icons.event,
                ),
                const Spacer(),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(provider, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (isVideo)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await AppPageRoute.push(
                      context,
                      TelehealthPrecallScreen(
                        appointmentId: id,
                        appointments: appointments,
                        providerName: provider,
                      ),
                    );
                  },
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