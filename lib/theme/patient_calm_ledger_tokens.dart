// GENERATED DESIGN SYSTEM TOKENS — AdventEMR Patient Mobile App (iOS & Android)
// Source of truth: /workspace/emr-remaining/repo/apps/staff-web/src/theme/calm-ledger-tokens.css
// Aligned with: /workspace/emr-design/tablet-app/flutter/calm_ledger_tokens.dart
// Dart 3 / Flutter Material 3 — Patient-tuned mobile ergonomics

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// Touch target & mobile layout constants for iOS (iPhone SE–Pro Max) & Android phones.
abstract final class PatientCalmLedgerLayout {
  /// Minimum interactive touch target for all patient mobile controls (48dp Material / >=44pt HIG).
  static const double kMinTouchTarget = 48.0;

  /// Primary CTA height (Book Visit, Join Video Visit, Pay Balance, Sign Consent).
  static const double kPrimaryButtonHeight = 52.0;

  /// Bottom navigation bar height (excluding OS safe-area bottom inset).
  static const double kBottomNavHeight = 64.0;

  /// Top clinic + proxy switcher header height.
  static const double kTopHeaderHeight = 56.0;

  /// Persistent proxy context strip height when viewing a dependent/family member.
  static const double kProxyBannerMinHeight = 40.0;

  /// Horizontal screen gutter on compact phones (< 380dp) vs standard phones (>= 380dp).
  static const double kGutterCompact = 16.0;
  static const double kGutterStandard = 20.0;

  /// Maximum readable content width when rendered on foldables or large phones in landscape.
  static const double kMaxContentWidth = 640.0;
}

/// 4dp spatial rhythm scale, tuned generously for patient clarity.
abstract final class PatientCalmLedgerSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  static const double cardPadding = 16.0;
  static const double sectionGap = 20.0;
  static const double listItemGap = 12.0;
}

/// Corner radii matching calm-ledger-tokens.css (6 / 8 / 10 / 999) + 12dp patient card extension.
abstract final class PatientCalmLedgerRadii {
  static const double sm = 6.0;
  static const double md = 8.0;
  static const double lg = 10.0;

  /// Patient-facing hero/dashboard card extension (soft, approachable without breaking Calm Ledger).
  static const double cardPatient = 12.0;
  static const double pill = 999.0;

  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderCardPatient = BorderRadius.all(Radius.circular(cardPatient));
  static const BorderRadius borderPill = BorderRadius.all(Radius.circular(pill));
}

/// Exact hex color tokens from calm-ledger-tokens.css (100% shared with staff-web & tablet-app).
abstract final class PatientCalmLedgerColors {
  // Surfaces
  static const Color bgCanvas = Color(0xFFF2F4F7);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color bgSubtle = Color(0xFFF7F8FA);
  static const Color bgSunken = Color(0xFFE9EDF2);
  static const Color bgHover = Color(0xFFEEF2F6);
  static const Color bgSelected = Color(0xFFE3EAF5);
  static const Color bgInverse = Color(0xFF1B2430);

  // Text
  static const Color text = Color(0xFF1B2430);
  static const Color textMuted = Color(0xFF4D5868);
  static const Color textSubtle = Color(0xFF5A6676);
  static const Color textOnAccent = Color(0xFFFFFFFF);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textDisabled = Color(0xFF98A2B0);

  // Borders & Focus
  static const Color border = Color(0xFFDDE2E9);
  static const Color borderStrong = Color(0xFFC6CDD7);
  static const Color borderInput = Color(0xFF7B8697);
  static const Color focusRing = Color(0xFF2C5CA6);

  // Primary Accent
  static const Color accent = Color(0xFF2C5CA6);
  static const Color accentHover = Color(0xFF224B8C);
  static const Color accentSubtle = Color(0xFFE3ECF8);
  static const Color accentFg = Color(0xFF234B8E);

  // Status: Success
  static const Color successSolid = Color(0xFF2E8A52);
  static const Color successFg = Color(0xFF1C6A3C);
  static const Color successSubtle = Color(0xFFE5F3EA);

  // Status: Warning
  static const Color warningSolid = Color(0xFFB07A10);
  static const Color warningFg = Color(0xFF7F5300);
  static const Color warningSubtle = Color(0xFFFBF0D9);

  // Status: Danger
  static const Color dangerSolid = Color(0xFFC2372B);
  static const Color dangerFg = Color(0xFFA82A20);
  static const Color dangerSubtle = Color(0xFFFBE8E6);

  // Status: Info
  static const Color infoSolid = Color(0xFF2D84B5);
  static const Color infoFg = Color(0xFF155F8C);
  static const Color infoSubtle = Color(0xFFDFF0F8);

  // Status: Neutral
  static const Color neutralSolid = Color(0xFF8792A2);
  static const Color neutralFg = Color(0xFF475263);
  static const Color neutralSubtle = Color(0xFFECEFF3);
}

/// Patient-tuned Inter typography (16sp body, tabular numerals, Dynamic Type safe).
abstract final class PatientCalmLedgerTypography {
  static const String fontFamily = 'Inter';

  static const List<FontFeature> numericFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
    FontFeature('cv11'),
  ];

  static TextTheme buildTextTheme() {
    const base = TextStyle(
      fontFamily: fontFamily,
      color: PatientCalmLedgerColors.text,
      fontFeatures: numericFeatures,
    );
    return TextTheme(
      displaySmall: base.copyWith(fontSize: 26, height: 32 / 26, fontWeight: FontWeight.w600, letterSpacing: -0.5),
      headlineMedium: base.copyWith(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w600, letterSpacing: -0.35),
      headlineSmall: base.copyWith(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600, letterSpacing: -0.2),
      titleMedium: base.copyWith(fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w600, letterSpacing: -0.1),
      titleSmall: base.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600),
      bodyLarge: base.copyWith(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400),
      bodyMedium: base.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400),
      bodySmall: base.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400, color: PatientCalmLedgerColors.textMuted),
      labelLarge: base.copyWith(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600),
      labelMedium: base.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w600),
      labelSmall: base.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500, color: PatientCalmLedgerColors.textSubtle),
    );
  }
}

/// Elevation shadows matching calm-ledger-tokens.css.
abstract final class PatientCalmLedgerShadows {
  static const List<BoxShadow> sm = <BoxShadow>[
    BoxShadow(color: Color(0x0D101828), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> md = <BoxShadow>[
    BoxShadow(color: Color(0x12101828), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A101828), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> overlay = <BoxShadow>[
    BoxShadow(color: Color(0x24101828), blurRadius: 32, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0F101828), blurRadius: 6, offset: Offset(0, 2)),
  ];
}