import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/auth_repository.dart';
import 'package:patient_portal/session/portal_session.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:patient_portal/widgets/proxy_context_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Proxy context bar switch back clears proxy patient', (tester) async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt',
      ApiClient.tenantSlugKey: 'demo',
      ApiClient.proxyPatientIdKey: 'child-1',
    });

    final client = ApiClient(
      httpClient: MockClient((request) async {
        final path = request.url.path;
        if (path.contains('proxy-access')) {
          return http.Response(
            jsonEncode({
              'proxies': [
                {
                  'patientId': 'child-1',
                  'displayName': 'Sam Patient',
                  'relationship': 'Child',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'patientId': 'self-1',
            'firstName': 'Alex',
            'lastName': 'Patient',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final auth = AuthRepository(client);
    final session = PortalSession(auth);
    await session.refresh();
    session.activeProxyPatientId = 'child-1';

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: Scaffold(body: ProxyContextBar(session: session)),
      ),
    );

    expect(find.textContaining('Sam Patient'), findsOneWidget);
    await tester.tap(find.text('Switch back'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ApiClient.proxyPatientIdKey), isNull);
    expect(session.activeProxyPatientId, isNull);
    client.close();
  });
}