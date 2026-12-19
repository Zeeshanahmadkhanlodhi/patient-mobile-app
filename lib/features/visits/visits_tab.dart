import 'package:flutter/material.dart';

import '../../api/appointments_repository.dart';
import '../../api/booking_repository.dart';
import '../../navigation/app_page_route.dart';
import '../../screens/public_booking_screen.dart';
import '../../screens/telehealth_precall_screen.dart';
import '../../session/portal_session.dart';
import '../../widgets/async_state.dart';
import '../../widgets/patient_status_chip.dart';

class VisitsTab extends StatefulWidget {
  const VisitsTab({
    super.key,
    required this.session,
    required this.appointments,
    required this.booking,
  });

  final PortalSession session;
  final AppointmentsRepository appointments;
  final BookingRepository booking;

  @override
  State<VisitsTab> createState() => _VisitsTabState();
}

class _VisitsTabState extends State<VisitsTab> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> all = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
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
      all = await widget.appointments.list();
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

  void _openBooking() {
    final key = widget.session.profile?['bookingPublicKey']?.toString() ??
        widget.session.profile?['tenantSlug']?.toString();
    AppPageRoute.push(
      context,
      PublicBookingScreen(booking: widget.booking, initialClinicKey: key),
    );
  }

  List<Map<String, dynamic>> _upcoming() {
    final now = DateTime.now();
    return [
      for (final row in all)
        if (_isUpcoming(row, now)) row,
    ];
  }

  List<Map<String, dynamic>> _past() {
    final now = DateTime.now();
    return [
      for (final row in all)
        if (!_isUpcoming(row, now)) row,
    ];
  }

  bool _isUpcoming(Map<String, dynamic> row, DateTime now) {
    final raw = row['startAt'] ?? row['start'];
    if (raw == null) return true;
    final dt = DateTime.tryParse(raw.toString());
    return dt == null || !dt.isBefore(now);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              Text('Visits', style: Theme.of(context).textTheme.headlineMedium),
              const Spacer(),
              FilledButton(onPressed: _openBooking, child: const Text('Book Visit')),
            ],
          ),
        ),
        TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: 'Upcoming (${_upcoming().length})'),
            const Tab(text: 'Past'),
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
                        _VisitList(
                          rows: _upcoming(),
                          appointments: widget.appointments,
                          onRefresh: _load,
                          emptyMessage: 'No upcoming visits scheduled.',
                        ),
                        _VisitList(
                          rows: _past(),
                          appointments: widget.appointments,
                          onRefresh: _load,
                          emptyMessage: 'No past visits yet.',
                          past: true,
                        ),
                      ],
                    ),
        ),
      ],
    );
  }
}

class _VisitList extends StatelessWidget {
  const _VisitList({
    required this.rows,
    required this.appointments,
    required this.onRefresh,
    required this.emptyMessage,
    this.past = false,
  });

  final List<Map<String, dynamic>> rows;
  final AppointmentsRepository appointments;
  final Future<void> Function() onRefresh;
  final String emptyMessage;
  final bool past;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(emptyMessage, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final row = rows[i];
          final isVideo = (row['visitType'] ?? row['type'] ?? '').toString().toLowerCase().contains('video');
          final id = (row['id'] ?? row['appointmentId']).toString();
          final provider = (row['providerName'] ?? row['provider'] ?? 'Provider').toString();
          final when = (row['startAt'] ?? row['start'] ?? '').toString();
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PatientStatusChip(
                        label: isVideo ? 'Video · Amazon Chime' : 'In-Person',
                        kind: isVideo ? PatientStatusKind.info : PatientStatusKind.neutral,
                      ),
                      const Spacer(),
                      if (!past)
                        const PatientStatusChip(label: 'Confirmed', kind: PatientStatusKind.success),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(when, style: Theme.of(context).textTheme.titleMedium),
                  Text(provider, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  if (!past && isVideo)
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              AppPageRoute.push(
                                context,
                                TelehealthPrecallScreen(
                                  appointmentId: id,
                                  appointments: appointments,
                                  providerName: provider,
                                ),
                              );
                            },
                            child: const Text('Join Video'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {},
                            child: const Text('Reschedule'),
                          ),
                        ),
                      ],
                    ),
                  if (!past)
                    TextButton(
                      onPressed: () async {
                        await appointments.cancelRequest(id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Cancel request sent to your clinic.')),
                          );
                        }
                        onRefresh();
                      },
                      child: const Text('Request Cancel'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}