import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normalizes gateway root to /api', () {
    expect(
      ApiClient.normalizeBaseUrl('https://portal.example.com'),
      'https://portal.example.com/api',
    );
    expect(
      ApiClient.normalizeBaseUrl('http://127.0.0.1:3000/api'),
      'http://127.0.0.1:3000/api',
    );
  });

  test('injects Authorization and X-Proxy-Patient-Id headers', () async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt-test',
      ApiClient.proxyPatientIdKey: 'dependent-42',
      ApiClient.tenantSlugKey: 'demo',
    });

    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer jwt-test');
        expect(request.headers['X-Proxy-Patient-Id'], 'dependent-42');
        expect(request.headers['X-Tenant'], 'demo');
        return http.Response(jsonEncode({'ok': true}), 200);
      }),
    );

    final data = await client.get('/portal/profile');
    expect(data['ok'], true);
    client.close();
  });

  test('tenant slug defaults to demo', () {
    expect(ApiClient.normalizeTenantSlug(''), 'demo');
    expect(ApiClient.normalizeTenantSlug(' Harbor '), 'harbor');
  });
}