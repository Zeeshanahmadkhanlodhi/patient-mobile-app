import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/documents_repository.dart';
import 'package:patient_portal/api/messages_repository.dart';
import 'package:patient_portal/screens/message_thread_screen.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Message composer shows upload progress and sends attachment', (tester) async {
    SharedPreferences.setMockInitialValues({
      ApiClient.accessTokenKey: 'jwt',
      ApiClient.tenantSlugKey: 'demo',
    });

    var uploaded = false;
    final client = ApiClient(
      httpClient: MockClient((request) async {
        if (request.method == 'GET' && request.url.path.contains('/messages/')) {
          return http.Response(
            jsonEncode({
              'subject': 'Care team',
              'messages': [
                {'body': 'Hello', 'fromPatient': false},
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.contains('/documents/upload')) {
          uploaded = true;
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return http.Response(
            jsonEncode({'documentId': 'doc-77'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'POST' && request.url.path.endsWith('/messages')) {
          return http.Response(jsonEncode({'ok': true}), 200);
        }
        return http.Response(jsonEncode({}), 200);
      }),
    );

    final messages = MessagesRepository(client);
    final docs = DocumentsRepository(client);

    Future<void> slowUpload() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPatientCalmLedgerTheme(),
        home: MessageThreadScreen(
          threadId: 'thread-1',
          messages: messages,
          clinicName: 'Demo Clinic',
          documents: docs,
          documentPicker: () async {
            await slowUpload();
            return (name: 'labs.pdf', bytes: [1, 2, 3]);
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byIcon(Icons.attach_file));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));

    expect(uploaded, isTrue);
    client.close();
  });
}