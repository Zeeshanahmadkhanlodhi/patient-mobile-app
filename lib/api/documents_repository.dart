import 'api_client.dart';

class DocumentsRepository {
  DocumentsRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> list() async {
    final data = await client.get('/portal/documents');
    final rows = data['documents'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  Future<Map<String, dynamic>> upload({
    required String fileName,
    required String contentBase64,
  }) {
    return client.post('/portal/documents/upload', {
      'fileName': fileName,
      'contentBase64': contentBase64,
    }, auth: true);
  }
}