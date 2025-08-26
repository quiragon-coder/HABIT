import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/trends_provider.dart';

class ExportResult {
  final String filename;
  final String mimeType;
  final String content; // UTF-8
  const ExportResult({
    required this.filename,
    required this.mimeType,
    required this.content,
  });
}

/// Export des totaux journaliers sur 365 jours (par activité) en CSV ou JSON.
///
/// ⚠️ Utilise les providers re-exposés dans `trends_provider.dart`.
class ExportService {
  /// CSV: date,minutes
  static Future<ExportResult> exportCsv(
      Ref ref,
      int activityId, {
        String activityName = 'activity',
      }) async {
    final data = await ref.read(last365DaysHeatmapProvider(activityId).future);

    final buf = StringBuffer()..writeln('date,minutes');
    for (final d in data) {
      final dayIso = d.day.toUtc().toIso8601String().split('T').first;
      buf.writeln('$dayIso,${d.minutes}');
    }

    return ExportResult(
      filename: '${activityName}_last365.csv',
      mimeType: 'text/csv',
      content: buf.toString(),
    );
  }

  /// JSON: [{ "date": "YYYY-MM-DD", "minutes": N }]
  static Future<ExportResult> exportJson(
      Ref ref,
      int activityId, {
        String activityName = 'activity',
      }) async {
    final data = await ref.read(last365DaysHeatmapProvider(activityId).future);

    final jsonList = [
      for (final d in data)
        {
          'date': d.day.toUtc().toIso8601String().split('T').first,
          'minutes': d.minutes,
        }
    ];

    final content =
    const JsonEncoder.withIndent('  ').convert(jsonList);

    return ExportResult(
      filename: '${activityName}_last365.json',
      mimeType: 'application/json',
      content: content,
    );
  }

  /// Copie un texte (ou le contenu d’un export) dans le presse-papiers.
  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  /// Pratique si tu as déjà un `ExportResult`.
  static Future<void> copyExportToClipboard(ExportResult r) async {
    await copyToClipboard(r.content);
  }
}
