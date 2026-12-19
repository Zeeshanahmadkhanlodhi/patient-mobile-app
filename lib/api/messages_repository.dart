import 'api_client.dart';

class MessagesRepository {
  MessagesRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> list() async {
    final data = await client.get('/portal/messages');
    final rows = data['messages'] ?? data['threads'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> thread(String id) => client.get('/portal/messages/$id');

  Future<Map<String, dynamic>> send({
    required String subject,
    required String body,
    String? channelId,
    String? documentId,
  }) {
    return client.post('/portal/messages', {
      'subject': subject,
      'body': body,
      if (channelId != null) 'channelId': channelId,
      if (documentId != null) 'documentId': documentId,
    }, auth: true);
  }

  Future<Map<String, dynamic>> markRead(String id) =>
      client.post('/portal/messages/$id/read', {}, auth: true);
}