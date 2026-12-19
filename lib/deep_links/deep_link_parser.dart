/// Pure deep-link parsing for emr-v2 patient mobile (unit-testable).
class DeepLinkParser {
  static const supportedSchemes = {'adventpatient', 'carepath'};

  static String? registrationToken(Uri uri) {
    if (supportedSchemes.contains(uri.scheme)) {
      if (uri.host == 'register') {
        if (uri.pathSegments.isNotEmpty) {
          return uri.pathSegments.first;
        }
        return uri.queryParameters['token'];
      }
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'register') {
        return uri.pathSegments[1];
      }
    }

    if ((uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.path.contains('/app-link/register/')) {
      final idx = uri.pathSegments.indexOf('register');
      if (idx >= 0 && uri.pathSegments.length > idx + 1) {
        return uri.pathSegments[idx + 1];
      }
    }
    return null;
  }

  static String? manageBookingToken(Uri uri) {
    if (supportedSchemes.contains(uri.scheme)) {
      if (uri.host == 'booking' && uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'manage') {
        return uri.pathSegments[1];
      }
      final segments = uri.pathSegments;
      final manageIdx = segments.indexOf('manage');
      if (segments.length > manageIdx + 1 && manageIdx > 0 && segments[manageIdx - 1] == 'booking') {
        return segments[manageIdx + 1];
      }
    }

    if ((uri.scheme == 'http' || uri.scheme == 'https')) {
      final segments = uri.pathSegments;
      final manageIdx = segments.indexOf('manage');
      if (manageIdx > 1 &&
          segments[manageIdx - 1] == 'booking' &&
          (segments[manageIdx - 2] == 'app-link' || segments.contains('app-link'))) {
        if (segments.length > manageIdx + 1) {
          return segments[manageIdx + 1];
        }
      }
    }
    return null;
  }

  static DeepLinkResetPassword? resetPassword(Uri uri) {
    final supportedScheme = supportedSchemes.contains(uri.scheme);
    final isHttpsBridge = (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.path.contains('app-link/reset-password');
    final isCustomPath = uri.host == 'reset-password' ||
        uri.path == '/reset-password' ||
        uri.path.endsWith('/reset-password');

    if (!supportedScheme && !isHttpsBridge && !isCustomPath) {
      return null;
    }

    final token = uri.queryParameters['token']?.trim() ?? '';
    final email = uri.queryParameters['email']?.trim() ?? '';
    if (token.isEmpty || email.isEmpty) {
      return null;
    }

    return DeepLinkResetPassword(
      token: token,
      email: email,
      tenant: uri.queryParameters['tenant']?.trim(),
    );
  }
}

class DeepLinkResetPassword {
  const DeepLinkResetPassword({
    required this.token,
    required this.email,
    this.tenant,
  });

  final String token;
  final String email;
  final String? tenant;
}