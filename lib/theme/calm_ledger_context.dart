import 'package:flutter/material.dart';

import 'patient_calm_ledger_theme.dart';

extension CalmLedgerContext on BuildContext {
  PatientCalmLedgerSemanticColors get calmLedger =>
      Theme.of(this).extension<PatientCalmLedgerSemanticColors>() ?? PatientCalmLedgerSemanticColors.light;
}