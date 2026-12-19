import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'api/auth_repository.dart';
import 'app/patient_portal_app.dart';
import 'deep_links/deep_link_service.dart';
import 'navigation/app_navigator.dart';
import 'navigation/app_page_route.dart';
import 'push/push_service.dart';
import 'security/app_lock_controller.dart';
import 'shell/patient_app_shell.dart';

final AppLockController globalAppLock = AppLockController();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthRepository(ApiClient());
  await PushService.instance.initialize(onOpened: (data) => _openFromPush(auth, data));
  await DeepLinkService.instance.start(auth: auth, navigatorKey: appNavigatorKey);
  runApp(PatientPortalApp(auth: auth, appLock: globalAppLock));
}

void _openFromPush(AuthRepository auth, Map<String, dynamic> data) {
  final nav = appNavigatorKey.currentState;
  if (nav == null) return;

  final type = (data['type'] ?? data['category'] ?? '').toString().toLowerCase();
  final tab = type.contains('billing') || type.contains('payment')
      ? 4
      : type.contains('appointment') || type.contains('visit')
          ? 1
          : 3;

  nav.push(
    AppPageRoute(
      builder: (_) => PatientAppShell(auth: auth, appLock: globalAppLock, initialTab: tab),
    ),
  );
}