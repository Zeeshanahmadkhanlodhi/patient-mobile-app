import 'package:flutter/material.dart';

import '../navigation/app_page_route.dart';
import '../screens/profile_hub_screen.dart';
import '../security/app_lock_controller.dart';
import '../session/portal_session.dart';
import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_theme.dart';
import '../theme/patient_calm_ledger_tokens.dart';

class ClinicHeader extends StatelessWidget {
  const ClinicHeader({super.key, required this.session, this.appLock});

  final PortalSession session;
  final AppLockController? appLock;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
  final monogram = _monogram(session.clinicName);

    return Material(
      color: sem.surface,
      child: Container(
        height: PatientCalmLedgerLayout.kTopHeaderHeight,
        padding: const EdgeInsets.symmetric(horizontal: PatientCalmLedgerSpacing.lg),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: sem.borderDefault)),
        ),
        child: Row(
          children: [
            _ClinicLogo(monogram: monogram, logoUrl: session.clinicLogoUrl),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                session.clinicName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (session.proxyLinks.isNotEmpty) _ProxySwitcher(session: session),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: 'Profile and security settings',
              child: IconButton(
                onPressed: () {
                  AppPageRoute.push(context, ProfileHubScreen(session: session, appLock: appLock));
                },
                icon: CircleAvatar(
                  radius: 18,
                  backgroundColor: sem.accentSubtle,
                  child: Text(
                    _monogram(session.patientDisplayName),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: sem.accentFg),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monogram(String value) {
    final parts = value.replaceAll(RegExp(r'[\[\]]'), '').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _ClinicLogo extends StatelessWidget {
  const _ClinicLogo({required this.monogram, this.logoUrl});

  final String monogram;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    if (logoUrl != null && logoUrl!.isNotEmpty) {
      return Image.network(
        logoUrl!,
        height: 28,
        width: 28,
        errorBuilder: (_, __, ___) => _tile(sem),
      );
    }
    return _tile(sem);
  }

  Widget _tile(PatientCalmLedgerSemanticColors sem) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: sem.accentSubtle,
        borderRadius: PatientCalmLedgerRadii.borderSm,
      ),
      child: Text(
        monogram,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: sem.accentFg,
        ),
      ),
    );
  }
}

class _ProxySwitcher extends StatelessWidget {
  const _ProxySwitcher({required this.session});

  final PortalSession session;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: OutlinedButton.icon(
        onPressed: () => _showProxySheet(context),
        icon: Icon(Icons.person_outline, size: 18, color: sem.accentFg),
        label: Text(
          session.isProxyMode
              ? (session.activeProxyRecord?['displayName'] ?? 'Proxy').toString()
              : session.patientDisplayName.split(' ').first,
          style: TextStyle(color: sem.accentFg),
        ),
      ),
    );
  }

  Future<void> _showProxySheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('My chart (Self)'),
                onTap: () {
                  session.switchToSelf();
                  Navigator.pop(context);
                },
              ),
              for (final row in session.proxyLinks)
                ListTile(
                  title: Text((row['displayName'] ?? row['name'] ?? 'Family member').toString()),
                  subtitle: Text((row['relationship'] ?? 'Proxy').toString()),
                  onTap: () {
                    final id = (row['patientId'] ?? row['id']).toString();
                    session.switchToProxy(id);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}