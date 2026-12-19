import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Verified emr-v2 portal/public API client for AdventEMR Patient Mobile.
class ApiClient {
  ApiClient({this.baseUrlOverride, this.tenantSlugOverride, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  static const defaultBaseUrl = 'http://127.0.0.1:3000/api';
  static const defaultTenantSlug = 'demo';
  static const baseUrlKey = 'api_base_url';
  static const tenantSlugKey = 'tenant_slug';
  static const accessTokenKey = 'access_token';
  static const proxyPatientIdKey = 'proxy_patient_id';

  final String? baseUrlOverride;
  final String? tenantSlugOverride;
  final http.Client _http;

  /// Normalize user-entered gateway root to `{origin}/api`.
  static String normalizeBaseUrl(String raw) {
    var url = raw.trim();
    if (url.isEmpty) {
      return defaultBaseUrl;
    }
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    url = url.replaceFirst(RegExp(r'/+$'), '');
    if (!url.endsWith('/api')) {
      url = '$url/api';
    }
    return url;
  }

  static String normalizeTenantSlug(String raw) {
    final slug = raw.trim().toLowerCase();
    return slug.isEmpty ? defaultTenantSlug : slug;
  }

  Future<String> baseUrl() async {
    if (baseUrlOverride != null) {
      return normalizeBaseUrl(baseUrlOverride!);
    }
    final prefs = await SharedPreferences.getInstance();
    return normalizeBaseUrl(prefs.getString(baseUrlKey) ?? defaultBaseUrl);
  }

  Future<String> tenantSlug() async {
    if (tenantSlugOverride != null) {
      return normalizeTenantSlug(tenantSlugOverride!);
    }
    final prefs = await SharedPreferences.getInstance();
    return normalizeTenantSlug(prefs.getString(tenantSlugKey) ?? defaultTenantSlug);
  }

  Future<String?> proxyPatientId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(proxyPatientIdKey);
  }

  Future<void> setProxyPatientId(String? patientId) async {
    final prefs = await SharedPreferences.getInstance();
    if (patientId == null || patientId.isEmpty) {
      await prefs.remove(proxyPatientIdKey);
    } else {
      await prefs.setString(proxyPatientIdKey, patientId);
    }
  }

  Future<void> saveEndpoint({required String baseUrl, required String tenantSlug}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(baseUrlKey, normalizeBaseUrl(baseUrl));
    await prefs.setString(tenantSlugKey, normalizeTenantSlug(tenantSlug));
  }

  Future<void> persistAccessToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accessTokenKey, token);
    await prefs.remove('token');
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(accessTokenKey);
    await prefs.remove('token');
    await prefs.remove(proxyPatientIdKey);
  }

  Future<String?> accessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessTokenKey) ?? prefs.getString('token');
  }

  Future<bool> hasSession() async {
    final token = await accessToken();
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, String>> headers({bool auth = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Tenant': await tenantSlug(),
    };

    if (auth) {
      final token = await accessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
      final proxyId = await proxyPatientId();
      if (proxyId != null && proxyId.isNotEmpty) {
        headers['X-Proxy-Patient-Id'] = proxyId;
      }
    }

    return headers;
  }

  Future<Map<String, dynamic>> get(String path, {bool auth = true}) async {
    try {
      final response = await _http.get(
        Uri.parse('${await baseUrl()}$path'),
        headers: await headers(auth: auth),
      );
      return _decode(response);
    } on http.ClientException catch (e) {
      throw ApiException(_connectionMessage(e));
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final response = await _http.post(
        Uri.parse('${await baseUrl()}$path'),
        headers: await headers(auth: auth),
        body: jsonEncode(body),
      );
      return _decode(response);
    } on http.ClientException catch (e) {
      throw ApiException(_connectionMessage(e));
    }
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    try {
      final response = await _http.patch(
        Uri.parse('${await baseUrl()}$path'),
        headers: await headers(auth: auth),
        body: jsonEncode(body),
      );
      return _decode(response);
    } on http.ClientException catch (e) {
      throw ApiException(_connectionMessage(e));
    }
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    bool auth = true,
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _http.delete(
        Uri.parse('${await baseUrl()}$path'),
        headers: await headers(auth: auth),
        body: body == null ? null : jsonEncode(body),
      );
      return _decode(response);
    } on http.ClientException catch (e) {
      throw ApiException(_connectionMessage(e));
    }
  }

  String _connectionMessage(http.ClientException error) {
    final detail = error.message.toLowerCase();
    if (detail.contains('connection refused') ||
        detail.contains('failed host lookup') ||
        detail.contains('network is unreachable') ||
        detail.contains('timed out')) {
      return 'Cannot reach the clinic portal. Check your connection and clinic URL, then try again.';
    }
    return error.message;
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = response.body;
    if (body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return <String, dynamic>{};
      }
      throw ApiException('Request failed (${response.statusCode})');
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw ApiException('Unexpected response from portal API');
    }
    if (response.statusCode >= 400) {
      throw ApiException(_errorMessage(decoded, response.statusCode));
    }
    return decoded;
  }

  String _errorMessage(Map<String, dynamic> decoded, int statusCode) {
    final message = decoded['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    final errors = decoded['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    }

    return 'Request failed ($statusCode)';
  }

  void close() => _http.close();
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}