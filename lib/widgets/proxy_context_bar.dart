import 'package:flutter/material.dart';

import '../session/portal_session.dart';
import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_tokens.dart';

class ProxyContextBar extends StatelessWidget {
  const ProxyContextBar({super.key, required this.session});

  final PortalSession session;

  @override
  Widget build(BuildContext context) {
    if (!session.isProxyMode) return const SizedBox.shrink();

    final sem = context.calmLedger;
    return Semantics(
      liveRegion: true,
      label: 'Viewing proxy chart for ${session.activeProxyRecord?['displayName'] ?? 'dependent'}',
      child: Material(
        color: sem.accentSubtle,
        child: Container(
          constraints: const BoxConstraints(minHeight: PatientCalmLedgerLayout.kProxyBannerMinHeight),
          padding: const EdgeInsets.symmetric(horizontal: PatientCalmLedgerSpacing.lg),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: sem.borderStrong)),
          ),
          child: Row(
            children: [
              Icon(Icons.people_outline, color: sem.accentFg, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  session.proxyBannerLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: sem.accentFg),
                ),
              ),
              TextButton(
                onPressed: session.switchToSelf,
                child: Text('Switch back', style: TextStyle(color: sem.accentFg)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}