import 'package:flutter/material.dart';

import '../navigation/app_page_route.dart';
import '../api/auth_repository.dart';
import '../security/app_lock_controller.dart';
import '../shell/patient_app_shell.dart';
import '../theme/calm_ledger_context.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.auth, required this.appLock});

  final AuthRepository auth;
  final AppLockController appLock;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await widget.appLock.initialize();
    Widget next = LoginScreen(auth: widget.auth, appLock: widget.appLock);
    try {
      if (await widget.auth.hasSession()) {
        await widget.auth.profile();
        next = PatientAppShell(auth: widget.auth, appLock: widget.appLock);
      }
    } catch (_) {
      await widget.auth.clearSession();
      next = LoginScreen(auth: widget.auth, appLock: widget.appLock);
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await AppPageRoute.pushReplacement(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sem.accentSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('CL', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: sem.accentFg)),
            ),
            const SizedBox(height: 16),
            Text('Patient Portal', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Secure access to your clinic care', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}