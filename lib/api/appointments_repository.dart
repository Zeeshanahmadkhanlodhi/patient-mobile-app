import 'api_client.dart';

class AppointmentsRepository {
  AppointmentsRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> list() async {
    final data = await client.get('/portal/appointments');
    final rows = data['appointments'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> telehealth(String appointmentId) =>
      client.get('/portal/appointments/$appointmentId/telehealth');

  Future<Map<String, dynamic>> cancelRequest(String appointmentId, {String? reason}) {
    return client.post('/portal/appointments/cancel-request', {
      'appointmentId': appointmentId,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    }, auth: true);
  }

  Future<List<Map<String, dynamic>>> questionnaires() async {
    final data = await client.get('/portal/questionnaires');
    final rows = data['questionnaires'] ?? data['items'] ?? data;
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> submitQuestionnaire(
    String instrument,
    Map<String, dynamic> responses,
  ) {
    return client.post('/portal/questionnaires/$instrument/submit', responses, auth: true);
  }

  Future<Map<String, dynamic>> publicTelehealthRoom(String roomCode) =>
      client.get('/public/telehealth/room/$roomCode', auth: false);
}