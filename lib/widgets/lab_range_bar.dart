import 'package:flutter/material.dart';

import '../theme/calm_ledger_context.dart';
import '../theme/patient_calm_ledger_theme.dart';
import '../theme/patient_calm_ledger_tokens.dart';
import 'patient_status_chip.dart';

class LabResultData {
  LabResultData({
    required this.testName,
    this.subtitle,
    this.value,
    this.unit,
    this.refLow,
    this.refHigh,
    this.flag,
    this.summary,
    this.resultedAt,
    this.previousValue,
    this.clinicianNote,
  });

  final String testName;
  final String? subtitle;
  final double? value;
  final String? unit;
  final double? refLow;
  final double? refHigh;
  final String? flag;
  final String? summary;
  final String? resultedAt;
  final double? previousValue;
  final String? clinicianNote;

  factory LabResultData.fromJson(Map<String, dynamic> json) {
    double? parseNum(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return LabResultData(
      testName: (json['testName'] ?? json['name'] ?? json['id'] ?? 'Lab result').toString(),
      subtitle: json['subtitle']?.toString(),
      value: parseNum(json['value']),
      unit: json['unit']?.toString(),
      refLow: parseNum(json['refLow'] ?? json['referenceLow']),
      refHigh: parseNum(json['refHigh'] ?? json['referenceHigh']),
      flag: json['flag']?.toString(),
      summary: json['summary']?.toString(),
      resultedAt: (json['resulted_at'] ?? json['resultedAt'])?.toString(),
      previousValue: parseNum(json['previousValue']),
      clinicianNote: (json['clinicianNote'] ?? json['providerNote'])?.toString(),
    );
  }

  bool get hasNumericRange => value != null && (refLow != null || refHigh != null);

  PatientStatusKind get statusKind {
    final f = (flag ?? '').toLowerCase();
    if (f.contains('critical') || f.contains('high') || f.contains('urgent')) {
      return PatientStatusKind.danger;
    }
    if (f.contains('border') || f.contains('slight') || f.contains('abnormal')) {
      return PatientStatusKind.warning;
    }
    if (f.contains('normal') || f.contains('range')) {
      return PatientStatusKind.success;
    }
    if (value != null && refHigh != null && value! > refHigh!) {
      return PatientStatusKind.warning;
    }
    return PatientStatusKind.neutral;
  }

  String get statusLabel => switch (statusKind) {
        PatientStatusKind.success => 'In normal range',
        PatientStatusKind.warning => 'Slightly high — review with doctor',
        PatientStatusKind.danger => 'Urgent — contact clinic',
        PatientStatusKind.info => 'Result available',
        PatientStatusKind.neutral => 'Resulted',
      };
}

class LabRangeBar extends StatelessWidget {
  const LabRangeBar({super.key, required this.data});

  final LabResultData data;

  @override
  Widget build(BuildContext context) {
    final sem = context.calmLedger;
    final valueText = data.value != null
        ? '${data.value}${data.unit != null ? ' ${data.unit}' : ''}'
        : (data.summary ?? 'See details');

    final ariaLabel = data.hasNumericRange
        ? '${data.testName}: $valueText, ${data.statusLabel}'
        : '${data.testName}: ${data.summary ?? valueText}';

    return Semantics(
      label: ariaLabel,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(PatientCalmLedgerSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data.testName, style: Theme.of(context).textTheme.titleMedium),
                        if (data.subtitle != null)
                          Text(
                            data.subtitle!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  PatientStatusChip(label: data.statusLabel, kind: data.statusKind),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      valueText,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontFeatures: PatientCalmLedgerTypography.numericFeatures,
                          ),
                    ),
                  ),
                  if (data.resultedAt != null)
                    Text(data.resultedAt!, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              if (data.hasNumericRange) ...[
                const SizedBox(height: 12),
                _RangeTrack(data: data, sem: sem),
              ],
              if (data.clinicianNote != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sem.info.subtle,
                    borderRadius: PatientCalmLedgerRadii.borderMd,
                  ),
                  child: Text(
                    data.clinicianNote!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeTrack extends StatelessWidget {
  const _RangeTrack({required this.data, required this.sem});

  final LabResultData data;
  final PatientCalmLedgerSemanticColors sem;

  @override
  Widget build(BuildContext context) {
    final low = data.refLow ?? 0;
    final high = data.refHigh ?? (data.value != null ? data.value! * 1.5 : 100);
    final span = (high - low).abs() < 0.001 ? 1.0 : (high - low);
    final minVis = low - span * 0.35;
    final maxVis = high + span * 0.35;
    final range = maxVis - minVis;
    final value = data.value!.clamp(minVis, maxVis);
    final marker = (value - minVis) / range;

    final markerColor = switch (data.statusKind) {
      PatientStatusKind.success => sem.success.solid,
      PatientStatusKind.warning => sem.warning.solid,
      PatientStatusKind.danger => sem.danger.solid,
      _ => sem.neutral.solid,
    };

    final normalStart = ((low - minVis) / range).clamp(0.0, 1.0);
    final normalEnd = ((high - minVis) / range).clamp(0.0, 1.0);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return SizedBox(
              height: 32,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: sem.sunken,
                      borderRadius: PatientCalmLedgerRadii.borderPill,
                    ),
                  ),
                  Positioned(
                    left: normalStart * w,
                    width: (normalEnd - normalStart) * w,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: sem.success.subtle,
                        border: Border.all(color: sem.success.solid, width: 1),
                        borderRadius: PatientCalmLedgerRadii.borderPill,
                      ),
                    ),
                  ),
                  Positioned(
                    left: (marker * w) - 7,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: markerColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: sem.surface, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${low.toStringAsFixed(1)}', style: Theme.of(context).textTheme.labelSmall),
            Text(
              'Normal ${high == low ? '' : '< ${high.toStringAsFixed(1)}'}${data.unit != null ? ' ${data.unit}' : ''}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            Text('${maxVis.toStringAsFixed(1)}', style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}