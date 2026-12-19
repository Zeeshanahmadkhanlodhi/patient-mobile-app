import 'package:flutter/material.dart';

import '../security/app_lock_controller.dart';
import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_tokens.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key, required this.controller, this.gateMode = false});

  final AppLockController controller;
  final bool gateMode;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String pinBuffer = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.controller.tryBiometricUnlock());
    widget.controller.addListener(_onLock);
  }

  void _onLock() {
    if (widget.gateMode && widget.controller.state == AppLockState.unlocked) {
      Navigator.of(context).maybePop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onLock);
    super.dispose();
  }

  Future<void> _addDigit(String digit) async {
    if (pinBuffer.length >= 6) return;
    pinBuffer += digit;
    setState(() {});
    if (pinBuffer.length == 6) {
      final ok = await widget.controller.verifyPin(pinBuffer);
      pinBuffer = '';
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect PIN. Try again or use biometrics.')),
        );
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Text('[Clinic Name]', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Enter your 6-digit PIN or use biometrics', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = i < pinBuffer.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? Theme.of(context).colorScheme.primary : Colors.transparent,
                      border: Border.all(color: sem.borderInput, width: 1.5),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => widget.controller.tryBiometricUnlock(),
                child: const Text('Unlock with Face ID / Fingerprint'),
              ),
              const Spacer(),
              _Keypad(onDigit: _addDigit, onBackspace: () {
                if (pinBuffer.isEmpty) return;
                pinBuffer = pinBuffer.substring(0, pinBuffer.length - 1);
                setState(() {});
              }),
              if (widget.gateMode) const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.2,
      ),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final key = keys[i];
        if (key.isEmpty) return const SizedBox.shrink();
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(PatientCalmLedgerLayout.kMinTouchTarget, PatientCalmLedgerLayout.kMinTouchTarget),
            shape: const CircleBorder(),
          ),
          onPressed: () {
            if (key == '⌫') {
              onBackspace();
            } else {
              onDigit(key);
            }
          },
          child: Text(key, style: Theme.of(context).textTheme.titleMedium),
        );
      },
    );
  }
}