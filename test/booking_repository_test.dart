import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:patient_portal/api/api_client.dart';
import 'package:patient_portal/api/booking_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('BookingRepository info uses public booking path', () async {
    SharedPreferences.setMockInitialValues({ApiClient.tenantSlugKey: 'demo'});
    var hit = '';
    final client = ApiClient(
      baseUrlOverride: 'http://example.com/api',
      httpClient: MockClient((req) async {
        hit = req.url.toString();
        return http.Response('{"clinicName":"Harbor Health"}', 200);
      }),
    );
    final repo = BookingRepository(client);
    final info = await repo.info('demo-clinic');
    expect(hit, contains('/public/booking/demo-clinic/info'));
    expect(info['clinicName'], 'Harbor Health');
    client.close();
  });
}