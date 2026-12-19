import 'api_client.dart';

class IntakeRepository {
  IntakeRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> pendingQuestionnaires() async {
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

  Future<Map<String, dynamic>> submitIntake({
    required String questionnaireId,
    required Map<String, dynamic> responses,
  }) {
    return client.post('/portal/intake', {
      'questionnaireId': questionnaireId,
      'responses': responses,
    }, auth: true);
  }
}