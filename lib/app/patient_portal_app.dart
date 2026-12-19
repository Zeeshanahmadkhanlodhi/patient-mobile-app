import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api/auth_repository.dart';
import '../security/app_lock_controller.dart';
import '../security/privacy_shield.dart';
import '../screens/app_lock_screen.dart';
import '../navigation/app_navigator.dart';
import '../screens/splash_screen.dart';
import '../theme/patient_calm_ledger_theme.dart';
import '../theme/patient_calm_ledger_tokens.dart';

class PatientPortalApp extends StatefulWidget {
  const PatientPortalApp({super.key, required this.auth, required this.appLock});

  final AuthRepository auth;
  final AppLockController appLock;

  @override
  State<PatientPortalApp> createState() => _PatientPortalAppState();
}

class _PatientPortalAppState extends State<PatientPortalApp> {
  @override
  void initState() {
    super.initState();
    widget.appLock.addListener(_onLock);
  }

  @override
  void dispose() {
    widget.appLock.removeListener(_onLock);
    super.dispose();
  }

  void _onLock() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final base = buildPatientCalmLedgerTheme();
    final theme = base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        fontFamily: PatientCalmLedgerTypography.fontFamily,
      ),
    );

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Patient Portal',
      theme: theme,
      builder: (context, child) {
        Widget content = child ?? const SizedBox.shrink();
        if (widget.appLock.state == AppLockState.locked) {
          content = AppLockScreen(controller: widget.appLock, gateMode: true);
        }
        return PrivacyShieldOverlay(child: content);
      },
      home: SplashScreen(auth: widget.auth, appLock: widget.appLock),
    );
  }
}