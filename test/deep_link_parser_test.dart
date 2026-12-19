import 'package:flutter_test/flutter_test.dart';
import 'package:patient_portal/deep_links/deep_link_parser.dart';

void main() {
  test('parses adventpatient registration token', () {
    final uri = Uri.parse('adventpatient://register/invite-abc-123');
    expect(DeepLinkParser.registrationToken(uri), 'invite-abc-123');
  });

  test('parses HTTPS app-link registration token', () {
    final uri = Uri.parse('https://portal.example.com/app-link/register/tok-99');
    expect(DeepLinkParser.registrationToken(uri), 'tok-99');
  });

  test('parses manage booking custom scheme', () {
    final uri = Uri.parse('adventpatient://booking/manage/mgmt-token-1');
    expect(DeepLinkParser.manageBookingToken(uri), 'mgmt-token-1');
  });

  test('parses HTTPS app-link manage booking token', () {
    final uri = Uri.parse('https://clinic.example.org/app-link/booking/manage/mgmt-55');
    expect(DeepLinkParser.manageBookingToken(uri), 'mgmt-55');
  });

  test('parses reset password query', () {
    final uri = Uri.parse(
      'adventpatient://reset-password?email=pat%40example.com&token=reset-1&tenant=demo',
    );
    final parsed = DeepLinkParser.resetPassword(uri);
    expect(parsed?.email, 'pat@example.com');
    expect(parsed?.token, 'reset-1');
    expect(parsed?.tenant, 'demo');
  });
}