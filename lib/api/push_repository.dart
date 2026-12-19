import 'dart:io';

import 'api_client.dart';

/// Push device registration — persisted via notification preferences when backend supports it.
class PushRepository {
  PushRepository(this.client);

  final ApiClient client;

  Future<void> registerDeviceToken(String token, {String? appVersion}) async {
    await client.patch('/portal/notification-preferences', {
      'pushDeviceToken': token,
      'pushPlatform': _platform(),
      if (appVersion != null) 'appVersion': appVersion,
      'hipaa_safe_preview': true,
    });
  }

  String _platform() {
    if (Platform.isIOS) return 'ios';
    if (Platform.isAndroid) return 'android';
    return 'unknown';
  }
}