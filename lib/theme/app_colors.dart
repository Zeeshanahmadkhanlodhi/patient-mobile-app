import 'package:flutter/material.dart';

import 'patient_calm_ledger_tokens.dart';

/// Shim aliases mapped to Calm Ledger tokens for incremental refactors.
abstract final class AppColors {
  static const Color cream = PatientCalmLedgerColors.bgCanvas;
  static const Color creamWarm = PatientCalmLedgerColors.bgSubtle;
  static const Color ink = PatientCalmLedgerColors.text;
  static const Color muted = PatientCalmLedgerColors.textMuted;
  static const Color line = PatientCalmLedgerColors.border;
  static const Color teal = PatientCalmLedgerColors.accent;
  static const Color tealDeep = PatientCalmLedgerColors.accentFg;
  static const Color tealSoft = PatientCalmLedgerColors.infoSolid;
  static const Color tealMist = PatientCalmLedgerColors.accentSubtle;
  static const Color fieldFill = PatientCalmLedgerColors.bgSurface;
  static const Color danger = PatientCalmLedgerColors.dangerSolid;
  static const Color warning = PatientCalmLedgerColors.warningSolid;
  static const Color shadow = Color(0x12101828);
}