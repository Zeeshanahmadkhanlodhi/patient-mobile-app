import 'package:flutter/material.dart';

import '../api/booking_repository.dart';
import '../theme/calm_ledger_context.dart';
import '../widgets/async_state.dart';

class ManageBookingScreen extends StatefulWidget {
  const ManageBookingScreen({
    super.key,
    required this.booking,
    required this.manageToken,
  });

  final BookingRepository booking;
  final String manageToken;

  @override
  State<ManageBookingScreen> createState() => _ManageBookingScreenState();
}

class _ManageBookingScreenState extends State<ManageBookingScreen> {
  bool loading = true;
  String? error;
  Map<String, dynamic>? details;
  final rescheduleStart = TextEditingController();
  final cancelReason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    rescheduleStart.dispose();
    cancelReason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      details = await widget.booking.manageBooking(widget.manageToken);
      if (mounted) {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          loading = false;
        });
      }
    }
  }

  Future<void> _cancel() async {
    try {
      await widget.booking.cancelManagedBooking(widget.manageToken, reason: cancelReason.text);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Visit cancel request submitted.')));
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _reschedule() async {
    try {
      await widget.booking.rescheduleManagedBooking(widget.manageToken, {
        'start': rescheduleStart.text.trim(),
      });
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Visit rescheduled.')));
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      appBar: AppBar(title: const Text('Manage booking')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? PortalErrorView(message: error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      (details?['providerName'] ?? details?['provider'] ?? 'Your visit').toString(),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text((details?['start'] ?? details?['startAt'] ?? '').toString()),
                    Text((details?['locationName'] ?? details?['location'] ?? '').toString()),
                    Text('Status: ${(details?['status'] ?? 'scheduled').toString()}', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 24),
                    Text('Reschedule', style: Theme.of(context).textTheme.titleMedium),
                    TextField(
                      controller: rescheduleStart,
                      decoration: const InputDecoration(
                        labelText: 'New start time (ISO 8601)',
                        hintText: '2026-12-21T10:30:00Z',
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: _reschedule, child: const Text('Request reschedule')),
                    const SizedBox(height: 24),
                    Text('Cancel visit', style: Theme.of(context).textTheme.titleMedium),
                    TextField(
                      controller: cancelReason,
                      decoration: const InputDecoration(labelText: 'Reason (optional)'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _cancel,
                      style: OutlinedButton.styleFrom(foregroundColor: sem.danger.fg),
                      child: const Text('Cancel this visit'),
                    ),
                  ],
                ),
    );
  }
}