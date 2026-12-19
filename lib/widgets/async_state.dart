import 'package:flutter/material.dart';

import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_tokens.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final sem = context.calmLedger;
    return Material(
      color: sem.warning.subtle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.wifi_off, size: 18, color: sem.warning.fg),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'You\'re offline — showing saved details where available.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: sem.warning.fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PortalErrorView extends StatelessWidget {
  const PortalErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: sem.danger.fg, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}

class ShimmerLine extends StatelessWidget {
  const ShimmerLine({super.key, this.height = 14, this.width = double.infinity});

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: sem.sunken,
        borderRadius: PatientCalmLedgerRadii.borderSm,
      ),
    );
  }
}