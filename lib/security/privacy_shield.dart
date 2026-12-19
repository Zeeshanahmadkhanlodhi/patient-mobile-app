import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/patient_calm_ledger_tokens.dart';

/// App-switcher privacy curtain (iOS resign-active overlay).
/// Android `FLAG_SECURE` is enabled via [PrivacyShieldService] method channel.
class PrivacyShieldOverlay extends StatefulWidget {
  const PrivacyShieldOverlay({super.key, required this.child, this.clinicMonogram});

  final Widget child;
  final String? clinicMonogram;

  @override
  State<PrivacyShieldOverlay> createState() => _PrivacyShieldOverlayState();
}

class _PrivacyShieldOverlayState extends State<PrivacyShieldOverlay> with WidgetsBindingObserver {
  bool _curtainVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PrivacyShieldService.enableSecureFlag();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _curtainVisible = state == AppLifecycleState.inactive || state == AppLifecycleState.paused;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_curtainVisible)
          Positioned.fill(
            child: Material(
              color: PatientCalmLedgerColors.bgCanvas,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PatientCalmLedgerColors.accentSubtle,
                        borderRadius: PatientCalmLedgerRadii.borderLg,
                      ),
                      child: Text(
                        widget.clinicMonogram ?? 'CL',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: PatientCalmLedgerColors.accentFg,
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Icon(Icons.lock_outline, color: PatientCalmLedgerColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Android recents/screenshot protection hook.
abstract final class PrivacyShieldService {
  static const _channel = MethodChannel('com.adventemr.patient/privacy');

  static Future<void> enableSecureFlag() async {
    try {
      await _channel.invokeMethod<void>('enableSecureFlag');
    } catch (_) {
      // No-op on iOS or when platform channel is unavailable (tests).
    }
  }
}