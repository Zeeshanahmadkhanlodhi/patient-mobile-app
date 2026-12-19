import 'package:flutter/material.dart';

import '../api/notifications_repository.dart';
import '../navigation/app_page_route.dart';
import '../screens/app_lock_screen.dart';
import '../screens/login_screen.dart';
import '../security/app_lock_controller.dart';
import '../session/portal_session.dart';
import '../theme/calm_ledger_context.dart';

class ProfileHubScreen extends StatefulWidget {
  const ProfileHubScreen({super.key, required this.session, this.appLock});

  final PortalSession session;
  final AppLockController? appLock;

  @override
  State<ProfileHubScreen> createState() => _ProfileHubScreenState();
}

class _ProfileHubScreenState extends State<ProfileHubScreen> {
  late final NotificationsRepository notifications;
  Map<String, dynamic>? prefs;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    notifications = NotificationsRepository(widget.session.auth.client);
    _load();
  }

  Future<void> _load() async {
    try {
      prefs = await notifications.preferences();
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.session.profile ?? {};
  final sem = context.calmLedger;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Security')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: Text(widget.session.patientDisplayName),
                    subtitle: Text(
                      [
                        if (p['email'] != null) p['email'],
                        if (p['mrn'] != null) 'MRN ${p['mrn']}',
                      ].join(' · '),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('App lock & PIN'),
                  subtitle: const Text('Face ID / fingerprint and 6-digit PIN'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    if (widget.appLock != null) {
                      AppPageRoute.push(context, AppLockScreen(controller: widget.appLock!));
                    }
                  },
                ),
                SwitchListTile(
                  title: const Text('HIPAA-safe lock-screen previews'),
                  subtitle: Text('Show only “You have a new message from ${widget.session.clinicName}”'),
                  value: prefs?['hipaa_safe_preview'] != false,
                  onChanged: (v) async {
                    await notifications.updatePreferences({'hipaa_safe_preview': v, 'hipaaSafePreview': v});
                    _load();
                  },
                ),
                SwitchListTile(
                  title: const Text('Email notifications'),
                  value: prefs?['email_enabled'] == true || prefs?['emailEnabled'] == true,
                  onChanged: (v) async {
                    await notifications.updatePreferences({'email_enabled': v, 'emailEnabled': v});
                    _load();
                  },
                ),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () async {
                    await widget.session.auth.logout();
                    if (!context.mounted) return;
                    AppPageRoute.pushReplacement(
                      context,
                      LoginScreen(auth: widget.session.auth),
                    );
                  },
                  child: Text('Sign out', style: TextStyle(color: sem.danger.fg)),
                ),
              ],
            ),
    );
  }
}