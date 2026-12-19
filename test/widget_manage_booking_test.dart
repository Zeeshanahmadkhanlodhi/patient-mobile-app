import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/booking_repository.dart';
import 'package:patient_portal/screens/manage_booking_screen.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Manage booking screen shows visit details', (tester) async {
    SharedPreferences.setMockInitialValues({ApiClient.tenantSlugKey: 'demo'});
    final client = ApiClient(
      baseUrlOverride: 'http://example.com/api',
      httpClient: MockClient((request) async {
        expect(request.url.toString(), contains('/public/booking/manage/tok-manage'));
        return http.Response(
          jsonEncode({
            'providerName': 'Dr. Lee',
            'start': '2026-12-21T15:00:00Z',
            'locationName': 'Main campus',
            'status': 'confirmed',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: ManageBookingScreen(
          booking: BookingRepository(client),
          manageToken: 'tok-manage',
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Dr. Lee').evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.text('Dr. Lee'), findsOneWidget);
    expect(find.text('Main campus'), findsOneWidget);
    expect(find.text('Request reschedule'), findsOneWidget);
    client.close();
  });
}