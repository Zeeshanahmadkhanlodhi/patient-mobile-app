// GENERATED MATERIAL 3 THEME — AdventEMR Patient Mobile App (iOS & Android)
// Consistent with /workspace/emr-design/tablet-app/flutter/calm_ledger_theme.dart
// Includes multi-tenant WCAG AA accent guardrail and Dynamic Type support.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'patient_calm_ledger_tokens.dart';

/// Triplet for each Calm Ledger semantic status (solid UI, fg text, subtle fill).
@immutable
class PatientStatusTriplet {
  const PatientStatusTriplet({
    required this.solid,
    required this.fg,
    required this.subtle,
  });

  final Color solid;
  final Color fg;
  final Color subtle;

  static PatientStatusTriplet lerp(PatientStatusTriplet a, PatientStatusTriplet b, double t) {
    return PatientStatusTriplet(
      solid: Color.lerp(a.solid, b.solid, t) ?? a.solid,
      fg: Color.lerp(a.fg, b.fg, t) ?? a.fg,
      subtle: Color.lerp(a.subtle, b.subtle, t) ?? a.subtle,
    );
  }
}

/// ThemeExtension exposing the complete Calm Ledger semantic surface, border & status palette.
@immutable
class PatientCalmLedgerSemanticColors extends ThemeExtension<PatientCalmLedgerSemanticColors> {
  const PatientCalmLedgerSemanticColors({
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.sunken,
    required this.hover,
    required this.selected,
    required this.inverse,
    required this.textPrimary,
    required this.textMuted,
    required this.textSubtle,
    required this.textDisabled,
    required this.textInverse,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderInput,
    required this.accentHover,
    required this.accentSubtle,
    required this.accentFg,
    required this.focusRing,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.neutral,
  });

  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color sunken;
  final Color hover;
  final Color selected;
  final Color inverse;

  final Color textPrimary;
  final Color textMuted;
  final Color textSubtle;
  final Color textDisabled;
  final Color textInverse;

  final Color borderDefault;
  final Color borderStrong;
  final Color borderInput;

  final Color accentHover;
  final Color accentSubtle;
  final Color accentFg;
  final Color focusRing;

  final PatientStatusTriplet success;
  final PatientStatusTriplet warning;
  final PatientStatusTriplet danger;
  final PatientStatusTriplet info;
  final PatientStatusTriplet neutral;

  static const PatientCalmLedgerSemanticColors light = PatientCalmLedgerSemanticColors(
    canvas: PatientCalmLedgerColors.bgCanvas,
    surface: PatientCalmLedgerColors.bgSurface,
    subtle: PatientCalmLedgerColors.bgSubtle,
    sunken: PatientCalmLedgerColors.bgSunken,
    hover: PatientCalmLedgerColors.bgHover,
    selected: PatientCalmLedgerColors.bgSelected,
    inverse: PatientCalmLedgerColors.bgInverse,
    textPrimary: PatientCalmLedgerColors.text,
    textMuted: PatientCalmLedgerColors.textMuted,
    textSubtle: PatientCalmLedgerColors.textSubtle,
    textDisabled: PatientCalmLedgerColors.textDisabled,
    textInverse: PatientCalmLedgerColors.textInverse,
    borderDefault: PatientCalmLedgerColors.border,
    borderStrong: PatientCalmLedgerColors.borderStrong,
    borderInput: PatientCalmLedgerColors.borderInput,
    accentHover: PatientCalmLedgerColors.accentHover,
    accentSubtle: PatientCalmLedgerColors.accentSubtle,
    accentFg: PatientCalmLedgerColors.accentFg,
    focusRing: PatientCalmLedgerColors.focusRing,
    success: PatientStatusTriplet(
      solid: PatientCalmLedgerColors.successSolid,
      fg: PatientCalmLedgerColors.successFg,
      subtle: PatientCalmLedgerColors.successSubtle,
    ),
    warning: PatientStatusTriplet(
      solid: PatientCalmLedgerColors.warningSolid,
      fg: PatientCalmLedgerColors.warningFg,
      subtle: PatientCalmLedgerColors.warningSubtle,
    ),
    danger: PatientStatusTriplet(
      solid: PatientCalmLedgerColors.dangerSolid,
      fg: PatientCalmLedgerColors.dangerFg,
      subtle: PatientCalmLedgerColors.dangerSubtle,
    ),
    info: PatientStatusTriplet(
      solid: PatientCalmLedgerColors.infoSolid,
      fg: PatientCalmLedgerColors.infoFg,
      subtle: PatientCalmLedgerColors.infoSubtle,
    ),
    neutral: PatientStatusTriplet(
      solid: PatientCalmLedgerColors.neutralSolid,
      fg: PatientCalmLedgerColors.neutralFg,
      subtle: PatientCalmLedgerColors.neutralSubtle,
    ),
  );

  @override
  PatientCalmLedgerSemanticColors copyWith({
    Color? accentHover,
    Color? accentSubtle,
    Color? accentFg,
    Color? focusRing,
  }) {
    return PatientCalmLedgerSemanticColors(
      canvas: canvas,
      surface: surface,
      subtle: subtle,
      sunken: sunken,
      hover: hover,
      selected: selected,
      inverse: inverse,
      textPrimary: textPrimary,
      textMuted: textMuted,
      textSubtle: textSubtle,
      textDisabled: textDisabled,
      textInverse: textInverse,
      borderDefault: borderDefault,
      borderStrong: borderStrong,
      borderInput: borderInput,
      accentHover: accentHover ?? this.accentHover,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      accentFg: accentFg ?? this.accentFg,
      focusRing: focusRing ?? this.focusRing,
      success: success,
      warning: warning,
      danger: danger,
      info: info,
      neutral: neutral,
    );
  }

  @override
  PatientCalmLedgerSemanticColors lerp(ThemeExtension<PatientCalmLedgerSemanticColors>? other, double t) {
    if (other is! PatientCalmLedgerSemanticColors) return this;
    return PatientCalmLedgerSemanticColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      subtle: Color.lerp(subtle, other.subtle, t) ?? subtle,
      sunken: Color.lerp(sunken, other.sunken, t) ?? sunken,
      hover: Color.lerp(hover, other.hover, t) ?? hover,
      selected: Color.lerp(selected, other.selected, t) ?? selected,
      inverse: Color.lerp(inverse, other.inverse, t) ?? inverse,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t) ?? textSubtle,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t) ?? textDisabled,
      textInverse: Color.lerp(textInverse, other.textInverse, t) ?? textInverse,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t) ?? borderDefault,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      borderInput: Color.lerp(borderInput, other.borderInput, t) ?? borderInput,
      accentHover: Color.lerp(accentHover, other.accentHover, t) ?? accentHover,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t) ?? accentSubtle,
      accentFg: Color.lerp(accentFg, other.accentFg, t) ?? accentFg,
      focusRing: Color.lerp(focusRing, other.focusRing, t) ?? focusRing,
      success: PatientStatusTriplet.lerp(success, other.success, t),
      warning: PatientStatusTriplet.lerp(warning, other.warning, t),
      danger: PatientStatusTriplet.lerp(danger, other.danger, t),
      info: PatientStatusTriplet.lerp(info, other.info, t),
      neutral: PatientStatusTriplet.lerp(neutral, other.neutral, t),
    );
  }
}

/// Multi-tenant contrast guardrail: falls back to Calm Ledger #2C5CA6 if clinic accent fails WCAG AA (4.5:1 vs white).
Color resolveTenantAccent(Color? clinicPrimary) {
  if (clinicPrimary == null) return PatientCalmLedgerColors.accent;
  final l1 = math.max(clinicPrimary.computeLuminance(), 1.0);
  final l2 = math.min(clinicPrimary.computeLuminance(), 1.0);
  final ratio = (l1 + 0.05) / (l2 + 0.05);
  return ratio >= 4.5 ? clinicPrimary : PatientCalmLedgerColors.accent;
}

/// Builds the AdventEMR Patient Mobile Material 3 ThemeData (iOS + Android).
ThemeData buildPatientCalmLedgerTheme({Color? tenantPrimaryAccent}) {
  final primary = resolveTenantAccent(tenantPrimaryAccent);
  final textTheme = PatientCalmLedgerTypography.buildTextTheme();

  final colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: PatientCalmLedgerColors.textOnAccent,
    primaryContainer: PatientCalmLedgerColors.accentSubtle,
    onPrimaryContainer: PatientCalmLedgerColors.accentFg,
    secondary: PatientCalmLedgerColors.infoSolid,
    onSecondary: PatientCalmLedgerColors.textInverse,
    secondaryContainer: PatientCalmLedgerColors.infoSubtle,
    onSecondaryContainer: PatientCalmLedgerColors.infoFg,
    error: PatientCalmLedgerColors.dangerSolid,
    onError: PatientCalmLedgerColors.textInverse,
    errorContainer: PatientCalmLedgerColors.dangerSubtle,
    onErrorContainer: PatientCalmLedgerColors.dangerFg,
    surface: PatientCalmLedgerColors.bgSurface,
    onSurface: PatientCalmLedgerColors.text,
    onSurfaceVariant: PatientCalmLedgerColors.textMuted,
    outline: PatientCalmLedgerColors.borderInput,
    outlineVariant: PatientCalmLedgerColors.border,
    surfaceContainerLowest: PatientCalmLedgerColors.bgSurface,
    surfaceContainerLow: PatientCalmLedgerColors.bgSubtle,
    surfaceContainer: PatientCalmLedgerColors.bgCanvas,
    surfaceContainerHigh: PatientCalmLedgerColors.bgSunken,
    surfaceContainerHighest: PatientCalmLedgerColors.bgHover,
    inverseSurface: PatientCalmLedgerColors.bgInverse,
    onInverseSurface: PatientCalmLedgerColors.textInverse,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: PatientCalmLedgerColors.bgCanvas,
    textTheme: textTheme,
    fontFamily: PatientCalmLedgerTypography.fontFamily,
    dividerTheme: const DividerThemeData(
      color: PatientCalmLedgerColors.border,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: PatientCalmLedgerColors.bgSurface,
      foregroundColor: PatientCalmLedgerColors.text,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: PatientCalmLedgerColors.bgSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: PatientCalmLedgerRadii.borderCardPatient,
        side: const BorderSide(color: PatientCalmLedgerColors.border, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(PatientCalmLedgerLayout.kMinTouchTarget, PatientCalmLedgerLayout.kPrimaryButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        backgroundColor: primary,
        foregroundColor: PatientCalmLedgerColors.textOnAccent,
        shape: const RoundedRectangleBorder(borderRadius: PatientCalmLedgerRadii.borderMd),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(PatientCalmLedgerLayout.kMinTouchTarget, PatientCalmLedgerLayout.kMinTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        foregroundColor: PatientCalmLedgerColors.accentFg,
        side: const BorderSide(color: PatientCalmLedgerColors.borderStrong, width: 1),
        shape: const RoundedRectangleBorder(borderRadius: PatientCalmLedgerRadii.borderMd),
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PatientCalmLedgerColors.bgSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderRadius: PatientCalmLedgerRadii.borderMd,
        borderSide: BorderSide(color: PatientCalmLedgerColors.borderInput, width: 1),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: PatientCalmLedgerRadii.borderMd,
        borderSide: BorderSide(color: PatientCalmLedgerColors.borderInput, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: PatientCalmLedgerRadii.borderMd,
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: PatientCalmLedgerRadii.borderMd,
        borderSide: BorderSide(color: PatientCalmLedgerColors.dangerSolid, width: 1.5),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: PatientCalmLedgerColors.textMuted),
      helperStyle: textTheme.bodySmall,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: PatientCalmLedgerLayout.kBottomNavHeight,
      backgroundColor: PatientCalmLedgerColors.bgSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: PatientCalmLedgerColors.accentSubtle,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelSmall?.copyWith(
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? PatientCalmLedgerColors.accentFg : PatientCalmLedgerColors.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? PatientCalmLedgerColors.accentFg : PatientCalmLedgerColors.textMuted,
        );
      }),
    ),
    extensions: const <ThemeExtension<dynamic>>[
      PatientCalmLedgerSemanticColors.light,
    ],
  );
}