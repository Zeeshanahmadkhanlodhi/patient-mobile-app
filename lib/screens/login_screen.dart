import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/auth_repository.dart';
import '../deep_links/deep_link_service.dart';
import '../navigation/app_page_route.dart';
import '../push/push_service.dart';
import '../security/app_lock_controller.dart';
import '../shell/patient_app_shell.dart';
import '../theme/calm_ledger_context.dart';
import 'forgot_password_screen.dart';
import 'invite_registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, this.appLock});

  final AuthRepository auth;
  final AppLockController? appLock;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final gatewayUrl = TextEditingController(text: ApiClient.defaultBaseUrl);
  final tenantSlug = TextEditingController(text: ApiClient.defaultTenantSlug);
  String? error;
  bool busy = false;
  bool obscure = true;
  bool showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _loadSavedEndpoint();
    WidgetsBinding.instance.addPostFrameCallback((_) => DeepLinkService.instance.flushPending());
  }

  Future<void> _loadSavedEndpoint() async {
    gatewayUrl.text = await widget.auth.client.baseUrl();
    tenantSlug.text = await widget.auth.client.tenantSlug();
    if (mounted) setState(() {});
  }

  Future<void> _signIn() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.auth.client.saveEndpoint(baseUrl: gatewayUrl.text, tenantSlug: tenantSlug.text);
      await widget.auth.login(email.text, password.text);
      await PushService.instance.syncToken(widget.auth);
      widget.appLock?.unlock();
      if (!mounted) return;
      await AppPageRoute.pushReplacement(
        context,
        PatientAppShell(auth: widget.auth, appLock: widget.appLock ?? AppLockController()),
      );
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          children: [
            Text('[Clinic Logo]', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: sem.textSubtle)),
            const SizedBox(height: 8),
            Text('[Clinic Name]', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Sign in with your patient portal email and password.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => obscure = !obscure),
                  icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: TextStyle(color: sem.danger.fg)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy ? null : _signIn,
                child: busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Sign in'),
              ),
            ),
            TextButton(
              onPressed: () {
                AppPageRoute.push(context, ForgotPasswordScreen(auth: widget.auth));
              },
              child: const Text('Forgot password?'),
            ),
            TextButton(
              onPressed: () async {
                final tokenCtrl = TextEditingController();
                final token = await showDialog<String>(
                  context: context,
                  builder: (ctx) {
                    return AlertDialog(
                      title: const Text('Registration invite'),
                      content: TextField(
                        controller: tokenCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Invite token',
                          helperText: 'Or open the invite link from your clinic email.',
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, tokenCtrl.text.trim()),
                          child: const Text('Continue'),
                        ),
                      ],
                    );
                  },
                );
                tokenCtrl.dispose();
                if (!context.mounted || token == null || token.isEmpty) {
                  return;
                }
                AppPageRoute.push(
                  context,
                  InviteRegistrationScreen(auth: widget.auth, token: token),
                );
              },
              child: const Text('Have an invite link?'),
            ),
            TextButton(
              onPressed: () => setState(() => showAdvanced = !showAdvanced),
              child: Text(showAdvanced ? 'Hide clinic connection' : 'Clinic connection settings'),
            ),
            if (showAdvanced) ...[
              const SizedBox(height: 8),
              TextField(
                controller: gatewayUrl,
                decoration: const InputDecoration(
                  labelText: 'emr-v2 gateway URL',
                  helperText: 'Example: https://portal.example.com/api',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tenantSlug,
                decoration: const InputDecoration(labelText: 'Tenant slug'),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Payments use InstaMed only. Protected health information stays encrypted on your device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}