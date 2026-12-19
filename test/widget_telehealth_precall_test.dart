import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/appointments_repository.dart';
import 'package:patient_portal/screens/telehealth_precall_screen.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Telehealth pre-call shows Chime readiness chips', (tester) async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt',
      ApiClient.tenantSlugKey: 'demo',
    });

    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.url.path, contains('/telehealth'));
        return http.Response(
          jsonEncode({
            'status': 'ready',
            'patientJoinUrl': 'https://chime.example/join/abc',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: TelehealthPrecallScreen(
          appointmentId: 'appt-1',
          appointments: AppointmentsRepository(client),
          providerName: 'Dr. Kim',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Kim'), findsOneWidget);
    expect(find.text('Join Video Visit'), findsOneWidget);
    expect(find.textContaining('Amazon Chime'), findsWidgets);
    client.close();
  });
}