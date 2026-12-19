import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_portal/theme/patient_calm_ledger_theme.dart';
import 'package:patient_portal/theme/patient_calm_ledger_tokens.dart';

void main() {
  test('resolveTenantAccent falls back when contrast < 4.5:1 vs white', () {
    final lowContrast = resolveTenantAccent(const Color(0xFFB8C4D8));
    expect(lowContrast, PatientCalmLedgerColors.accent);

    final strong = resolveTenantAccent(const Color(0xFF1B4F9C));
    expect(strong, isNot(PatientCalmLedgerColors.accent));
  });

  test('buildPatientCalmLedgerTheme wires semantic extension', () {
    final theme = buildPatientCalmLedgerTheme();
    final sem = theme.extension<PatientCalmLedgerSemanticColors>();
    expect(sem, isNotNull);
    expect(sem!.canvas, PatientCalmLedgerColors.bgCanvas);
  });
}