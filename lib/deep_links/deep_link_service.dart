import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../api/auth_repository.dart';
import '../api/booking_repository.dart';
import '../navigation/app_page_route.dart';
import '../screens/invite_registration_screen.dart';
import '../screens/manage_booking_screen.dart';
import '../screens/reset_password_screen.dart';
import 'deep_link_parser.dart';

/// Deep links: `adventpatient://register/<token>`, `adventpatient://booking/manage/<token>`, reset password, HTTPS app-link paths.
class DeepLinkService {
  DeepLinkService._();

  static final DeepLinkService instance = DeepLinkService._();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  AuthRepository? _auth;
  GlobalKey<NavigatorState>? _navigatorKey;
  Uri? _pending;

  Future<void> start({
    required AuthRepository auth,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    _auth = auth;
    _navigatorKey = navigatorKey;

    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        await _handle(initial);
      }
    } catch (_) {}

    await _sub?.cancel();
    _sub = _appLinks.uriLinkStream.listen(_handle);
  }

  Future<void> flushPending() async {
    final pending = _pending;
    if (pending == null) {
      return;
    }
    _pending = null;
    await _handle(pending);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }

  Future<void> _handle(Uri uri) async {
    final auth = _auth;
    final nav = _navigatorKey?.currentState;
    if (auth == null) {
      return;
    }

    final registration = DeepLinkParser.registrationToken(uri);
    if (registration != null) {
      if (nav == null) {
        _pending = uri;
        return;
      }
      nav.push(
        AppPageRoute(
          builder: (_) => InviteRegistrationScreen(auth: auth, token: registration),
        ),
      );
      return;
    }

    final manageToken = DeepLinkParser.manageBookingToken(uri);
    if (manageToken != null) {
      if (nav == null) {
        _pending = uri;
        return;
      }
      final booking = BookingRepository(auth.client);
      nav.push(
        AppPageRoute(
          builder: (_) => ManageBookingScreen(booking: booking, manageToken: manageToken),
        ),
      );
      return;
    }

    final reset = DeepLinkParser.resetPassword(uri);
    if (reset == null) {
      return;
    }

    if (reset.tenant != null && reset.tenant!.isNotEmpty) {
      final baseUrl = await auth.client.baseUrl();
      await auth.client.saveEndpoint(baseUrl: baseUrl, tenantSlug: reset.tenant!);
    }

    if (nav == null) {
      _pending = uri;
      return;
    }

    nav.push(
      AppPageRoute(
        builder: (_) => ResetPasswordScreen(
          auth: auth,
          initialEmail: reset.email,
          initialToken: reset.token,
        ),
      ),
    );
  }
}