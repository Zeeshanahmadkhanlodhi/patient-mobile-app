import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../theme/calm_ledger_context.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.auth});

  final AuthRepository auth;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  bool busy = false;
  String? message;
  String? error;

  Future<void> _submit() async {
    setState(() {
      busy = true;
      error = null;
      message = null;
    });
    try {
      await widget.auth.forgotPassword(email.text.trim());
      setState(() => message = 'If an account exists, a reset link will be emailed shortly.');
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your clinic email. Password reset uses the emr-v2 portal when your clinic has it enabled.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: TextStyle(color: sem.danger.fg)),
            ],
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(message!, style: TextStyle(color: sem.success.fg)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : _submit,
              child: const Text('Send reset link'),
            ),
          ],
        ),
      ),
    );
  }
}