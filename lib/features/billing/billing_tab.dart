import 'package:flutter/material.dart';
import '../../api/billing_repository.dart';
import '../../services/payment_launcher.dart';
import '../../session/portal_session.dart';
import '../../theme/calm_ledger_context.dart';
import '../../widgets/async_state.dart';
import '../../widgets/patient_status_chip.dart';

class BillingTab extends StatefulWidget {
  const BillingTab({
    super.key,
    required this.session,
    required this.billing,
    this.paymentLauncher,
  });

  final PortalSession session;
  final BillingRepository billing;
  final PaymentLauncher? paymentLauncher;

  @override
  State<BillingTab> createState() => _BillingTabState();
}

class _BillingTabState extends State<BillingTab> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> statements = [];
  int balanceCents = 0;
  final customAmount = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    customAmount.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      statements = await widget.billing.statements();
      balanceCents = 0;
      for (final s in statements) {
        final c = s['balanceCents'] ?? s['balance_cents'] ?? s['amountDueCents'];
        if (c is num) {
          balanceCents += c.toInt();
        }
      }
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

  PaymentLauncher get _payments => widget.paymentLauncher ?? UrlLauncherPaymentLauncher();

  Future<void> _pay(int amountCents) async {
    final session = await widget.billing.createPaymentSession(amountCents: amountCents);
    final url = session['paymentPageUrl']?.toString();
    if (url == null || url.isEmpty) {
      throw Exception('InstaMed payment URL was not returned.');
    }
    if (!await _payments.openPaymentPage(url)) {
      throw Exception('Could not open InstaMed secure checkout.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Text('Billing', style: Theme.of(context).textTheme.headlineMedium),
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? PortalErrorView(message: error!, onRetry: _load)
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Balance due', style: Theme.of(context).textTheme.bodySmall),
                                  Text(
                                    '\$${(balanceCents / 100).toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.displaySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: balanceCents > 0 ? () => _pay(balanceCents) : null,
                                    icon: const Icon(Icons.lock_outline),
                                    label: const Text('Continue to InstaMed Payment'),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: customAmount,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'Pay another amount (USD)',
                                      prefixText: '\$ ',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () async {
                                      final parsed = double.tryParse(customAmount.text.replaceAll(',', ''));
                                      if (parsed == null) return;
                                      await _pay((parsed * 100).round());
                                    },
                                    child: const Text('Pay custom amount'),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(Icons.verified_user_outlined, size: 16, color: sem.textMuted),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Secure healthcare checkout powered by InstaMed. ${widget.session.clinicName} does not store your card number.',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Statements', style: Theme.of(context).textTheme.titleMedium),
                          for (final s in statements) ...[
                            const SizedBox(height: 8),
                            Card(
                              child: ListTile(
                                title: Text((s['description'] ?? s['serviceDate'] ?? 'Statement').toString()),
                                subtitle: Text((s['statementDate'] ?? s['date'] ?? '').toString()),
                                trailing: PatientStatusChip(
                                  label: (s['status'] ?? 'Due').toString(),
                                  kind: PatientStatusKind.warning,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
        ),
      ],
    );
  }
}