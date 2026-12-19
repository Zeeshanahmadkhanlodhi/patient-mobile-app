import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/auth_repository.dart';
import 'package:patient_portal/api/billing_repository.dart';
import 'package:patient_portal/features/billing/billing_tab.dart';
import 'package:patient_portal/services/payment_launcher.dart';
import 'package:patient_portal/session/portal_session.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingPaymentLauncher implements PaymentLauncher {
  String? lastUrl;

  @override
  Future<bool> openPaymentPage(String paymentPageUrl) async {
    lastUrl = paymentPageUrl;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Billing launches InstaMed payment session URL', (tester) async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt',
      ApiClient.tenantSlugKey: 'demo',
    });

    final launcher = _RecordingPaymentLauncher();
    final client = ApiClient(
      baseUrlOverride: 'http://example.com/api',
      httpClient: MockClient((request) async {
        if (request.url.path.contains('/statements')) {
          return http.Response(
            jsonEncode({
              'statements': [
                {'balanceCents': 2500},
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/payments/session')) {
          return http.Response(
            jsonEncode({'paymentPageUrl': 'https://pay.instamed.com/checkout/session-abc'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(jsonEncode({}), 200);
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: BillingTab(
          session: PortalSession(AuthRepository(client)),
          billing: BillingRepository(client),
          paymentLauncher: launcher,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to InstaMed Payment'));
    await tester.pumpAndSettle();

    expect(launcher.lastUrl, 'https://pay.instamed.com/checkout/session-abc');
    client.close();
  });
}