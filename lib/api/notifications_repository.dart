import 'api_client.dart';

class NotificationsRepository {
  NotificationsRepository(this.client);

  final ApiClient client;

  Future<Map<String, dynamic>> preferences() => client.get('/portal/notification-preferences');

  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> patch) =>
      client.patch('/portal/notification-preferences', patch);

  Future<List<Map<String, dynamic>>> channels() async {
    final data = await client.get('/portal/communications/channels');
    final rows = data['channels'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }
}