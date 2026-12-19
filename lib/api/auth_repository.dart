import 'api_client.dart';

class AuthRepository {
  AuthRepository(this.client);

  final ApiClient client;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final tenantSlug = await client.tenantSlug();
    final data = await client.post('/portal/auth/login', {
      'tenantSlug': tenantSlug,
      'email': email.trim(),
      'password': password,
    });
    final token = (data['accessToken'] ?? data['access_token'] ?? data['token']) as String?;
    if (token == null || token.isEmpty) {
      throw ApiException('Sign-in succeeded but no access token was returned.');
    }
    await client.persistAccessToken(token);
    return data;
  }

  Future<Map<String, dynamic>> profile() => client.get('/portal/profile');

  Future<List<Map<String, dynamic>>> proxyAccess() async {
    final data = await client.get('/portal/proxy-access');
    final rows = data['proxies'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> grantProxyAccess({
    required String proxyEmail,
    required String relationship,
  }) {
    return client.post('/portal/proxy-access', {
      'proxyEmail': proxyEmail,
      'relationship': relationship,
    }, auth: true);
  }

  Future<Map<String, dynamic>> submitIntake({
    required String questionnaireId,
    required Map<String, dynamic> responses,
  }) {
    return client.post('/portal/intake', {
      'questionnaireId': questionnaireId,
      'responses': responses,
    }, auth: true);
  }

  Future<List<Map<String, dynamic>>> consentHistory() async {
    final data = await client.get('/portal/consent-history');
    final rows = data['consents'] ?? data['items'] ?? data;
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> registrationInvite(String token) =>
      client.get('/public/registration/$token', auth: false);

  Future<Map<String, dynamic>> completeRegistrationInvite(
    String token,
    Map<String, dynamic> payload,
  ) =>
      client.patch('/public/registration/$token', payload, auth: false);

  /// Proposed backend — kept for UI with graceful failure messaging.
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    return client.post('/portal/auth/forgot-password', {
      'email': email,
      'tenantSlug': await client.tenantSlug(),
    });
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) {
    return client.post('/portal/auth/reset-password', {
      'email': email,
      'token': token,
      'password': password,
      'passwordConfirmation': passwordConfirmation,
    });
  }

  Future<bool> hasSession() => client.hasSession();

  Future<void> clearSession() => client.clearSession();

  Future<void> logout() async {
    try {
      await client.post('/portal/auth/logout', {}, auth: true);
    } finally {
      await client.clearSession();
    }
  }

  Future<void> switchToSelf() => client.setProxyPatientId(null);

  Future<void> switchToProxy(String patientId) => client.setProxyPatientId(patientId);
}