import 'package:flutter/material.dart';

import '../api/booking_repository.dart';
import '../services/payment_launcher.dart';
import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_tokens.dart';

/// Multi-step public booking (`/api/public/booking/:key/*`).
class PublicBookingScreen extends StatefulWidget {
  const PublicBookingScreen({
    super.key,
    required this.booking,
    this.initialClinicKey,
    this.paymentLauncher,
  });

  final BookingRepository booking;
  final String? initialClinicKey;
  final PaymentLauncher? paymentLauncher;

  @override
  State<PublicBookingScreen> createState() => _PublicBookingScreenState();
}

class _PublicBookingScreenState extends State<PublicBookingScreen> {
  int step = 0;
  bool busy = false;
  String? error;

  final clinicKeyCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final depositCtrl = TextEditingController();

  Map<String, dynamic>? bookingInfo;
  List<Map<String, dynamic>> locations = [];
  List<Map<String, dynamic>> providers = [];
  List<Map<String, dynamic>> slots = [];

  String? selectedLocationId;
  String? selectedProviderId;
  String? selectedSlotStart;
  bool otpVerified = false;
  Map<String, dynamic>? confirmation;
  bool depositRequired = false;
  int depositCents = 0;

  PaymentLauncher get _payments => widget.paymentLauncher ?? UrlLauncherPaymentLauncher();

  @override
  void initState() {
    super.initState();
    clinicKeyCtrl.text = widget.initialClinicKey ?? '';
  }

  @override
  void dispose() {
    clinicKeyCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    otpCtrl.dispose();
    depositCtrl.dispose();
    super.dispose();
  }

  String get _clinicKey => clinicKeyCtrl.text.trim();

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> _loadClinic() async {
    await _run(() async {
      bookingInfo = await widget.booking.info(_clinicKey);
      locations = await widget.booking.locations(_clinicKey);
      depositRequired = bookingInfo?['depositRequired'] == true;
      depositCents = (bookingInfo?['depositCents'] as num?)?.toInt() ?? 0;
      if (locations.length == 1) {
        selectedLocationId = (locations.first['id'] ?? locations.first['locationId']).toString();
      }
      setState(() => step = 1);
    });
  }

  Future<void> _loadProviders() async {
    await _run(() async {
      providers = await widget.booking.providers(_clinicKey, locationId: selectedLocationId);
      setState(() => step = 2);
    });
  }

  Future<void> _loadSlots() async {
    await _run(() async {
      slots = await widget.booking.slots(_clinicKey, {
        'providerId': selectedProviderId!,
        'locationId': ?selectedLocationId,
      });
      setState(() => step = 3);
    });
  }

  Future<void> _sendOtp() async {
    await _run(() async {
      await widget.booking.sendOtp(_clinicKey, {
        'email': emailCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
      });
      setState(() => step = 4);
    });
  }

  Future<void> _verifyOtp() async {
    await _run(() async {
      await widget.booking.verifyOtp(_clinicKey, {
        'email': emailCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'code': otpCtrl.text.trim(),
      });
      otpVerified = true;
      setState(() => step = depositRequired ? 5 : 6);
    });
  }

  Future<void> _payDepositIfNeeded() async {
    if (!depositRequired || depositCents <= 0) {
      setState(() => step = 6);
      return;
    }
    await _run(() async {
      final custom = int.tryParse(depositCtrl.text.trim());
      final cents = custom ?? depositCents;
      final session = await widget.booking.bookingPaymentSession(_clinicKey, amountCents: cents);
      final url = session['paymentPageUrl']?.toString();
      if (url == null) {
        throw Exception('InstaMed deposit URL missing');
      }
      await _payments.openPaymentPage(url);
      setState(() => step = 6);
    });
  }

  Future<void> _confirmBooking() async {
    await _run(() async {
      confirmation = await widget.booking.bookAppointment(_clinicKey, {
        'locationId': selectedLocationId,
        'providerId': selectedProviderId,
        'start': selectedSlotStart,
        'email': emailCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'otpVerified': otpVerified,
      });
      setState(() => step = 7);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      appBar: AppBar(title: const Text('Book a visit')),
      body: Column(
        children: [
          LinearProgressIndicator(value: (step + 1) / 8),
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(error!, style: TextStyle(color: sem.danger.fg)),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(PatientCalmLedgerSpacing.lg),
              children: [
                Text('Step ${step + 1} of 8', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 12),
                if (step == 0) ..._stepClinic(),
                if (step == 1) ..._stepLocation(),
                if (step == 2) ..._stepProvider(),
                if (step == 3) ..._stepSlots(),
                if (step == 4) ..._stepContact(),
                if (step == 5) ..._stepDeposit(),
                if (step == 6) ..._stepReview(),
                if (step == 7) ..._stepDone(),
              ],
            ),
          ),
          if (busy) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }

  List<Widget> _stepClinic() {
    return [
      const Text('Enter your clinic online booking key.'),
      const SizedBox(height: 12),
      TextField(
        controller: clinicKeyCtrl,
        decoration: const InputDecoration(labelText: 'Booking key'),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: busy ? null : _loadClinic, child: const Text('Continue')),
    ];
  }

  List<Widget> _stepLocation() {
    return [
      Text(bookingInfo?['clinicName']?.toString() ?? 'Select location'),
      const SizedBox(height: 12),
      for (final loc in locations)
        RadioListTile<String>(
          title: Text((loc['name'] ?? loc['label'] ?? 'Location').toString()),
          value: (loc['id'] ?? loc['locationId']).toString(),
          groupValue: selectedLocationId,
          onChanged: busy
              ? null
              : (v) {
                  setState(() => selectedLocationId = v);
                },
        ),
      FilledButton(
        onPressed: busy || selectedLocationId == null ? null : _loadProviders,
        child: const Text('Choose provider'),
      ),
    ];
  }

  List<Widget> _stepProvider() {
    return [
      for (final p in providers)
        RadioListTile<String>(
          title: Text((p['name'] ?? p['displayName'] ?? 'Provider').toString()),
          subtitle: Text((p['specialty'] ?? '').toString()),
          value: (p['id'] ?? p['providerId']).toString(),
          groupValue: selectedProviderId,
          onChanged: busy
              ? null
              : (v) {
                  setState(() => selectedProviderId = v);
                },
        ),
      FilledButton(
        onPressed: busy || selectedProviderId == null ? null : _loadSlots,
        child: const Text('Pick a time'),
      ),
    ];
  }

  List<Widget> _stepSlots() {
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final slot in slots)
            ChoiceChip(
              label: Text((slot['start'] ?? slot['label'] ?? 'Slot').toString()),
              selected: selectedSlotStart == (slot['start'] ?? slot['startAt'])?.toString(),
              onSelected: busy
                  ? null
                  : (_) {
                      setState(() {
                        selectedSlotStart = (slot['start'] ?? slot['startAt']).toString();
                      });
                    },
            ),
        ],
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: busy || selectedSlotStart == null ? null : () => setState(() => step = 4),
        child: const Text('Verify contact'),
      ),
    ];
  }

  List<Widget> _stepContact() {
    return [
      TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
      const SizedBox(height: 12),
      TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Mobile phone')),
      const SizedBox(height: 16),
      FilledButton(onPressed: busy ? null : _sendOtp, child: const Text('Send verification code')),
      const SizedBox(height: 12),
      TextField(
        controller: otpCtrl,
        decoration: const InputDecoration(labelText: 'Verification code'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: busy || otpCtrl.text.trim().length < 4 ? null : _verifyOtp,
        child: const Text('Verify code'),
      ),
    ];
  }

  List<Widget> _stepDeposit() {
    return [
      const Text('Optional InstaMed copay/deposit before confirming.'),
      const SizedBox(height: 8),
      Text('Suggested deposit: \$${(depositCents / 100).toStringAsFixed(2)}'),
      TextField(
        controller: depositCtrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Deposit amount (USD, optional override)'),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: busy ? null : _payDepositIfNeeded,
        icon: const Icon(Icons.lock_outline),
        label: const Text('Continue to InstaMed deposit'),
      ),
      TextButton(onPressed: busy ? null : () => setState(() => step = 6), child: const Text('Skip deposit')),
    ];
  }

  List<Widget> _stepReview() {
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Location: $selectedLocationId'),
              Text('Provider: $selectedProviderId'),
              Text('Time: $selectedSlotStart'),
              Text('Email: ${emailCtrl.text}'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: busy ? null : _confirmBooking, child: const Text('Confirm appointment')),
    ];
  }

  List<Widget> _stepDone() {
    return [
      const Icon(Icons.check_circle_outline, size: 48),
      const SizedBox(height: 12),
      const Text('Your visit is booked.'),
      if (confirmation?['manageToken'] != null)
        Text('Manage link token: ${confirmation!['manageToken']}'),
      const SizedBox(height: 16),
      FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
    ];
  }
}