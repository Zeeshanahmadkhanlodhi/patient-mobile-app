import 'api_client.dart';

class BookingRepository {
  BookingRepository(this.client);

  final ApiClient client;

  Future<Map<String, dynamic>> info(String clinicKey) =>
      client.get('/public/booking/$clinicKey/info', auth: false);

  Future<List<Map<String, dynamic>>> locations(String clinicKey) async {
    final data = await client.get('/public/booking/$clinicKey/locations', auth: false);
    return _rows(data, 'locations');
  }

  Future<List<Map<String, dynamic>>> providers(String clinicKey, {String? locationId}) async {
    final suffix = locationId == null ? '' : '?locationId=${Uri.encodeQueryComponent(locationId)}';
    final data = await client.get('/public/booking/$clinicKey/providers$suffix', auth: false);
    return _rows(data, 'providers');
  }

  Future<List<Map<String, dynamic>>> slots(String clinicKey, Map<String, String> query) async {
    final qs = query.entries.map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}').join('&');
    final data = await client.get('/public/booking/$clinicKey/slots?$qs', auth: false);
    return _rows(data, 'slots');
  }

  Future<Map<String, dynamic>> sendOtp(String clinicKey, Map<String, dynamic> body) =>
      client.post('/public/booking/$clinicKey/otp/send', body, auth: false);

  Future<Map<String, dynamic>> verifyOtp(String clinicKey, Map<String, dynamic> body) =>
      client.post('/public/booking/$clinicKey/otp/verify', body, auth: false);

  Future<Map<String, dynamic>> bookingPaymentSession(String clinicKey, {required int amountCents}) =>
      client.post('/public/booking/$clinicKey/payments/session', {
        'amountCents': amountCents,
      }, auth: false);

  Future<Map<String, dynamic>> bookAppointment(String clinicKey, Map<String, dynamic> body) =>
      client.post('/public/booking/$clinicKey/appointments', body, auth: false);

  Future<Map<String, dynamic>> manageBooking(String token) =>
      client.get('/public/booking/manage/$token', auth: false);

  Future<Map<String, dynamic>> cancelManagedBooking(String token, {String? reason}) =>
      client.post('/public/booking/manage/$token/cancel', {
        'reason': ?(reason != null && reason.isNotEmpty ? reason : null),
      }, auth: false);

  Future<Map<String, dynamic>> rescheduleManagedBooking(String token, Map<String, dynamic> body) =>
      client.post('/public/booking/manage/$token/reschedule', body, auth: false);

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String key) {
    final rows = data[key] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }
}