import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/booking_repository.dart';
import 'package:patient_portal/screens/public_booking_screen.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  http.Response jsonOk(Map<String, dynamic> body) =>
      http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});

  testWidgets('Public booking stepper loads clinic and location', (tester) async {
    SharedPreferences.setMockInitialValues({ApiClient.tenantSlugKey: 'demo'});
    final client = ApiClient(
      baseUrlOverride: 'http://example.com/api',
      httpClient: MockClient((request) async {
        final path = request.url.toString();
        if (path.contains('/public/booking/demo-clinic/info')) {
          return jsonOk({'clinicName': 'Harbor Health', 'depositRequired': false});
        }
        if (path.contains('/public/booking/demo-clinic/locations')) {
          return jsonOk({
            'locations': [
              {'id': 'loc-1', 'name': 'Downtown'},
            ],
          });
        }
        return jsonOk({});
      }),
    );
    final booking = BookingRepository(client);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: PublicBookingScreen(booking: booking, initialClinicKey: 'demo-clinic'),
      ),
    );
    await tester.tap(find.text('Continue'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Harbor Health').evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.text('Harbor Health'), findsOneWidget);
    expect(find.text('Downtown'), findsOneWidget);
    client.close();
  });
}