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
import 'package:patient_portal/session/portal_session.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:patient_portal/widgets/lab_range_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    final theme = buildPatientCalmLedgerTheme();
    return MaterialApp(theme: theme, home: Scaffold(body: child));
  }

  testWidgets('LabRangeBar renders structured result', (tester) async {
    await tester.pumpWidget(
      wrap(
        LabRangeBar(
          data: LabResultData(
            testName: 'Hemoglobin A1c',
            value: 7.1,
            unit: '%',
            refLow: 4.0,
            refHigh: 5.7,
            flag: 'slightly_high',
          ),
        ),
      ),
    );
    expect(find.text('Hemoglobin A1c'), findsOneWidget);
    expect(find.textContaining('7.1'), findsWidgets);
  });

  testWidgets('LabRangeBar legacy summary fallback', (tester) async {
    await tester.pumpWidget(
      wrap(
        LabRangeBar(
          data: LabResultData.fromJson({
            'id': 'legacy-1',
            'summary': 'Your provider posted a new result.',
            'resulted_at': 'Dec 14, 2026',
          }),
        ),
      ),
    );
    expect(find.textContaining('new result'), findsOneWidget);
  });

  testWidgets('Billing tab shows InstaMed CTA', (tester) async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt',
      ApiClient.tenantSlugKey: 'demo',
    });
    final client = ApiClient(
      baseUrlOverride: 'http://example.com/api',
      httpClient: MockClient((request) async {
        return http.Response(jsonEncode({'statements': []}), 200);
      }),
    );
    final auth = AuthRepository(client);
    final session = PortalSession(auth);
    await tester.pumpWidget(
      wrap(
        BillingTab(
          session: session,
          billing: BillingRepository(client),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('InstaMed'), findsWidgets);
    client.close();
  });
}