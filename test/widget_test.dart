import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_portal/theme/patient_calm_ledger_tokens.dart';

void main() {
  test('Calm Ledger accent token matches design system', () {
    expect(PatientCalmLedgerColors.accent, const Color(0xFF2C5CA6));
  });
}