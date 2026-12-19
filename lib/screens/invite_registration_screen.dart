import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../navigation/app_page_route.dart';
import '../screens/login_screen.dart';

class InviteRegistrationScreen extends StatefulWidget {
  const InviteRegistrationScreen({super.key, required this.auth, required this.token});

  final AuthRepository auth;
  final String token;

  @override
  State<InviteRegistrationScreen> createState() => _InviteRegistrationScreenState();
}

class _InviteRegistrationScreenState extends State<InviteRegistrationScreen> {
  Map<String, dynamic>? invite;
  bool loading = true;
  String? error;
  final password = TextEditingController();
  final confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      invite = await widget.auth.registrationInvite(widget.token);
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

  Future<void> _submit() async {
    if (password.text != confirm.text) {
      setState(() => error = 'Passwords do not match.');
      return;
    }
    await widget.auth.completeRegistrationInvite(widget.token, {
      'password': password.text,
    });
    if (!mounted) return;
    AppPageRoute.pushReplacement(context, LoginScreen(auth: widget.auth));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete registration')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (error != null) Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  Text('Welcome — finish setting up your portal account.', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Create password'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirm,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Confirm password'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _submit, child: const Text('Complete registration')),
                ],
              ),
            ),
    );
  }
}