import 'package:flutter_test/flutter_test.dart';
import 'package:patient_portal/security/app_lock_controller.dart';

void main() {
  test('default timeout is five minutes', () {
    final controller = AppLockController();
    expect(controller.timeout, AppLockTimeout.fiveMinutes);
    expect(controller.state, AppLockState.locked);
    controller.lock();
    expect(controller.state, AppLockState.locked);
    controller.unlock();
    expect(controller.state, AppLockState.unlocked);
  });

  test('PIN must be 6 digits', () async {
    final controller = AppLockController();
    expect(
      () => controller.setPin('12345'),
      throwsArgumentError,
    );
  });
}