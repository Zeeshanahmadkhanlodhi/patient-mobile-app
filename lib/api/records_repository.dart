import 'api_client.dart';

class RecordsRepository {
  RecordsRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> labResults() async {
    final data = await client.get('/portal/lab-results');
    return _rows(data, 'results', alt: 'labResults');
  }

  Future<List<Map<String, dynamic>>> visitSummaries() async {
    final data = await client.get('/portal/visit-summaries');
    return _rows(data, 'summaries');
  }

  Future<List<Map<String, dynamic>>> refillRequests() async {
    final data = await client.get('/portal/refill-requests');
    return _rows(data, 'requests');
  }

  Future<Map<String, dynamic>> requestRefill(String prescriptionId, {String? note, String? pharmacyId}) {
    return client.post('/portal/refill-requests', {
      'prescriptionId': prescriptionId,
      if (note != null && note.isNotEmpty) 'note': note,
      if (pharmacyId != null) 'pharmacyId': pharmacyId,
    }, auth: true);
  }

  Future<Map<String, dynamic>> chartShare({required int ttlHours, required int maxAccesses}) {
    return client.post('/portal/chart-share', {
      'ttlHours': ttlHours,
      'maxAccesses': maxAccesses,
    }, auth: true);
  }

  Future<Map<String, dynamic>> exportSummary() => client.get('/portal/records/export');

  Future<Map<String, dynamic>> fhirBundle() => client.get('/portal/patient-access/bundle');

  Future<Map<String, dynamic>> transmitRecords({required String recipient, required String format}) {
    return client.post('/portal/records/transmit', {
      'recipient': recipient,
      'format': format,
    }, auth: true);
  }

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String key, {String? alt}) {
    final rows = data[key] ?? (alt != null ? data[alt] : null) ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }
}