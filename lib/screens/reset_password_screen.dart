import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../theme/calm_ledger_context.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.auth,
    this.initialEmail,
    this.initialToken,
  });

  final AuthRepository auth;
  final String? initialEmail;
  final String? initialToken;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final TextEditingController email;
  late final TextEditingController token;
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool busy = false;
  String? error;
  String? message;

  @override
  void initState() {
    super.initState();
    email = TextEditingController(text: widget.initialEmail ?? '');
    token = TextEditingController(text: widget.initialToken ?? '');
  }

  Future<void> _submit() async {
    if (password.text != confirm.text) {
      setState(() => error = 'Passwords do not match.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.auth.resetPassword(
        email: email.text.trim(),
        token: token.text.trim(),
        password: password.text,
        passwordConfirmation: confirm.text,
      );
      setState(() => message = 'Password updated. You can sign in with your new password.');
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
      appBar: AppBar(title: const Text('Reset password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: token, decoration: const InputDecoration(labelText: 'Reset token')),
            const SizedBox(height: 12),
            TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'New password')),
            const SizedBox(height: 12),
            TextField(controller: confirm, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm password')),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: TextStyle(color: sem.danger.fg)),
            ],
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(message!, style: TextStyle(color: sem.success.fg)),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : _submit, child: const Text('Update password')),
          ],
        ),
      ),
    );
  }
}