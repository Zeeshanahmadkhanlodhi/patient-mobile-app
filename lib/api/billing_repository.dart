import 'api_client.dart';

class BillingRepository {
  BillingRepository(this.client);

  final ApiClient client;

  Future<List<Map<String, dynamic>>> statements() async {
    final data = await client.get('/portal/statements');
    final rows = data['statements'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return [
        for (final row in rows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    return [];
  }

  /// InstaMed hosted checkout — opens [paymentPageUrl] in system browser / auth session.
  Future<Map<String, dynamic>> createPaymentSession({required int amountCents}) {
    return client.post('/portal/payments/session', {
      'amountCents': amountCents,
    }, auth: true);
  }
}