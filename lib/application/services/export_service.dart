import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/unified_providers.dart' show databaseProvider;

class ExportService {
  final Ref ref;
  ExportService(this.ref);

  Future<Map<DateTime, Duration>> _loadTotals({DateTime? from, DateTime? to}) async {
    final db = ref.watch(databaseProvider);
    final now = DateTime.now().toUtc();
    final start = (from ?? now.subtract(const Duration(days: 365))).toUtc();
    final end = (to ?? now).toUtc();

    final q = db.select(db.sessions)..where((s) => s.startUtc.isBiggerOrEqual(drift.Variable(start.millisecondsSinceEpoch)));
    final sessions = await q.get();

    final map = <DateTime, Duration>{};

    for (final s in sessions) {
      final int sMs = s.startUtc;
      final int eMs = s.endUtc ?? DateTime.now().toUtc().millisecondsSinceEpoch;
      DateTime sDt = DateTime.fromMillisecondsSinceEpoch(sMs, isUtc: true);
      DateTime eDt = DateTime.fromMillisecondsSinceEpoch(eMs, isUtc: true);
      if (eDt.isBefore(sDt)) continue;
      if (sDt.isAfter(end)) continue;

      DateTime day = DateTime.utc(sDt.year, sDt.month, sDt.day);
      final DateTime lastDay = DateTime.utc(eDt.year, eDt.month, eDt.day);

      while (!day.isAfter(lastDay)) {
        final DateTime dayStart = day;
        final DateTime dayEnd = day.add(const Duration(days: 1));

        final segmentStart = sDt.isAfter(dayStart) ? sDt : dayStart;
        final segmentEnd = eDt.isBefore(dayEnd) ? eDt : dayEnd;

        final segment = segmentEnd.isAfter(segmentStart)
            ? segmentEnd.difference(segmentStart)
            : Duration.zero;

        map[day] = (map[day] ?? Duration.zero) + segment;
        day = day.add(const Duration(days: 1));
      }
    }
    // clip to range
    final clipped = <DateTime, Duration>{};
    map.forEach((d, dur) {
      if (!d.isBefore(start) && !d.isAfter(end)) {
        clipped[d] = dur;
      }
    });
    return clipped;
  }

  String _csvFrom(Map<DateTime, Duration> map) {
    final keys = map.keys.toList()..sort();
    final sb = StringBuffer('date,minutes\n');
    for (final d in keys) {
      final mins = map[d]!.inMinutes;
      final iso = d.toIso8601String().split('T').first;
      sb.writeln('$iso,$mins');
    }
    return sb.toString();
  }

  String _jsonFrom(Map<DateTime, Duration> map) {
    final keys = map.keys.toList()..sort();
    final list = [
      for (final d in keys) {'date': d.toIso8601String().split('T').first, 'minutes': map[d]!.inMinutes}
    ];
    return const JsonEncoder.withIndent('  ').convert(list);
  }

  Future<String> exportDailyTotalsCsv() async => _csvFrom(await _loadTotals());
  Future<String> exportCsv() async => exportDailyTotalsCsv();
  Future<String> exportJson() async => _jsonFrom(await _loadTotals());

  Future<String> exportCsvRange(DateTime from, DateTime to) async => _csvFrom(await _loadTotals(from: from, to: to));
  Future<String> exportJsonRange(DateTime from, DateTime to) async => _jsonFrom(await _loadTotals(from: from, to: to));

  Future<void> copyToClipboard(String text) async => Clipboard.setData(ClipboardData(text: text));
}
