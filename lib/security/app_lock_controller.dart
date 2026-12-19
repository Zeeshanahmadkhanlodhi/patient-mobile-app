import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

enum AppLockTimeout { immediate, oneMinute, fiveMinutes, fifteenMinutes }

enum AppLockState { unlocked, locked, authenticating }

class AppLockController extends ChangeNotifier {
  AppLockController({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _localAuth = localAuth ?? LocalAuthentication();

  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  static const _pinHashKey = 'app_lock_pin_hash';
  static const _biometricKey = 'app_lock_biometric';
  static const _timeoutKey = 'app_lock_timeout';

  AppLockState state = AppLockState.locked;
  AppLockTimeout timeout = AppLockTimeout.fiveMinutes;
  bool biometricEnabled = true;
  int failedPinAttempts = 0;

  Timer? _idleTimer;
  Future<void> initialize() async {
    timeout = await _readTimeout();
    biometricEnabled = (await _storage.read(key: _biometricKey)) != 'false';
    final hasPin = await _storage.read(key: _pinHashKey);
    if (hasPin == null) {
      state = AppLockState.unlocked;
    } else {
      state = AppLockState.locked;
    }
    notifyListeners();
  }

  bool get pinConfigured => state == AppLockState.unlocked || true;

  Future<bool> hasPin() async => (await _storage.read(key: _pinHashKey)) != null;

  Future<void> setPin(String pin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw ArgumentError('PIN must be exactly 6 digits');
    }
    await _storage.write(key: _pinHashKey, value: base64Encode(utf8.encode(pin)));
    state = AppLockState.unlocked;
    notifyListeners();
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.read(key: _pinHashKey);
    final ok = stored != null && stored == base64Encode(utf8.encode(pin));
    if (ok) {
      failedPinAttempts = 0;
      unlock();
      return true;
    }
    failedPinAttempts++;
    notifyListeners();
    return false;
  }

  Future<bool> tryBiometricUnlock({String reason = 'Unlock your patient portal'}) async {
    if (!biometricEnabled) return false;
    if (!await _localAuth.isDeviceSupported()) return false;

    state = AppLockState.authenticating;
    notifyListeners();

    try {
      final ok = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (ok) {
        unlock();
      } else {
        state = AppLockState.locked;
        notifyListeners();
      }
      return ok;
    } catch (_) {
      state = AppLockState.locked;
      notifyListeners();
      return false;
    }
  }

  void touchActivity() {
    _idleTimer?.cancel();
    if (state != AppLockState.unlocked) return;

    final duration = _timeoutDuration(timeout);
    if (duration == Duration.zero) return;

    _idleTimer = Timer(duration, lock);
  }

  void lock() {
    _idleTimer?.cancel();
    state = AppLockState.locked;
    notifyListeners();
  }

  void unlock() {
    state = AppLockState.unlocked;
    touchActivity();
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool value) async {
    biometricEnabled = value;
    await _storage.write(key: _biometricKey, value: value ? 'true' : 'false');
    notifyListeners();
  }

  Future<void> setTimeout(AppLockTimeout value) async {
    timeout = value;
    await _storage.write(key: _timeoutKey, value: value.name);
    touchActivity();
    notifyListeners();
  }

  Duration _timeoutDuration(AppLockTimeout value) => switch (value) {
        AppLockTimeout.immediate => Duration.zero,
        AppLockTimeout.oneMinute => const Duration(minutes: 1),
        AppLockTimeout.fiveMinutes => const Duration(minutes: 5),
        AppLockTimeout.fifteenMinutes => const Duration(minutes: 15),
      };

  Future<AppLockTimeout> _readTimeout() async {
    final raw = await _storage.read(key: _timeoutKey);
    return AppLockTimeout.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AppLockTimeout.fiveMinutes,
    );
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }
}