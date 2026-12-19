import 'package:flutter/material.dart';

import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_tokens.dart';

enum PatientStatusKind { success, warning, danger, info, neutral }

class PatientStatusChip extends StatelessWidget {
  const PatientStatusChip({
    super.key,
    required this.label,
    required this.kind,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final PatientStatusKind kind;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    final triplet = switch (kind) {
      PatientStatusKind.success => sem.success,
      PatientStatusKind.warning => sem.warning,
      PatientStatusKind.danger => sem.danger,
      PatientStatusKind.info => sem.info,
      PatientStatusKind.neutral => sem.neutral,
    };

    final defaultIcon = switch (kind) {
      PatientStatusKind.success => Icons.check_circle_outline,
      PatientStatusKind.warning => Icons.warning_amber_rounded,
      PatientStatusKind.danger => Icons.error_outline,
      PatientStatusKind.info => Icons.info_outline,
      PatientStatusKind.neutral => Icons.circle,
    };

    return Semantics(
      label: semanticLabel ?? label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: triplet.subtle,
          borderRadius: PatientCalmLedgerRadii.borderPill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? defaultIcon, size: 14, color: triplet.fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: triplet.fg),
            ),
          ],
        ),
      ),
    );
  }
}