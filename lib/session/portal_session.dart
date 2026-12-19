import 'package:flutter/foundation.dart';

import '../api/auth_repository.dart';

/// Active portal session: profile, tenant branding, proxy context.
class PortalSession extends ChangeNotifier {
  PortalSession(this.auth);

  final AuthRepository auth;

  Map<String, dynamic>? profile;
  List<Map<String, dynamic>> proxyLinks = [];
  String? activeProxyPatientId;
  bool loading = false;
  String? error;
  bool offline = false;

  String get clinicName => (profile?['clinicName'] ?? profile?['tenantName'] ?? '[Clinic Name]').toString();

  String? get clinicLogoUrl => profile?['clinicLogoUrl']?.toString();

  String? get tenantAccentHex => profile?['tenantAccent']?.toString();

  String get patientDisplayName {
    final p = profile;
    if (p == null) return 'Patient';
    final first = (p['firstName'] ?? p['first_name'] ?? '').toString();
    final last = (p['lastName'] ?? p['last_name'] ?? '').toString();
    final full = '$first $last'.trim();
    return full.isEmpty ? 'Patient' : full;
  }

  String get selfPatientId => (profile?['patientId'] ?? profile?['id'] ?? '').toString();

  bool get isProxyMode =>
      activeProxyPatientId != null &&
      activeProxyPatientId!.isNotEmpty &&
      activeProxyPatientId != selfPatientId;

  Map<String, dynamic>? get activeProxyRecord {
    if (!isProxyMode) return null;
    for (final row in proxyLinks) {
      final id = (row['patientId'] ?? row['id'] ?? '').toString();
      if (id == activeProxyPatientId) return row;
    }
    return null;
  }

  String get proxyBannerLabel {
    final rec = activeProxyRecord;
    if (rec == null) return 'Viewing proxy chart';
    final name = (rec['displayName'] ?? rec['name'] ?? 'Family member').toString();
    final rel = (rec['relationship'] ?? 'Proxy').toString();
    return 'Viewing care for $name ($rel) · Proxy access';
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) {
      loading = profile == null;
      error = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        auth.profile(),
        auth.proxyAccess(),
        auth.client.proxyPatientId(),
      ]);
      profile = Map<String, dynamic>.from(results[0] as Map);
      proxyLinks = results[1] as List<Map<String, dynamic>>;
      activeProxyPatientId = results[2] as String?;
      offline = false;
      error = null;
    } catch (e) {
      if (profile == null) {
        error = e.toString();
      } else {
        offline = true;
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> switchToSelf() async {
    await auth.switchToSelf();
    activeProxyPatientId = null;
    notifyListeners();
    await refresh(silent: true);
  }

  Future<void> switchToProxy(String patientId) async {
    await auth.switchToProxy(patientId);
    activeProxyPatientId = patientId;
    notifyListeners();
    await refresh(silent: true);
  }
}