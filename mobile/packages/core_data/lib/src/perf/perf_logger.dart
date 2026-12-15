import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/saarthi_database.dart';

/// Records inference latency, RSS memory, and battery telemetry to Drift and JSONL export.
class PerfLogger {
  PerfLogger(this._db);

  final SaarthiDatabase _db;

  Future<void> logMetric({
    required String category,
    required String name,
    required double value,
    required String unit,
  }) async {
    await _db.insertPerfMetric(
      PerfMetricsCompanion.insert(
        category: category,
        name: name,
        value: value,
        unit: unit,
      ),
    );
  }

  Future<void> logMemorySnapshot(String tag) async {
    final rssMb = ProcessInfo.currentRss / (1024 * 1024);
    await logMetric(
      category: 'memory',
      name: tag,
      value: double.parse(rssMb.toStringAsFixed(2)),
      unit: 'MB',
    );
  }

  Future<String> exportMetricsJson() async {
    final rows = await _db.getRecentPerfMetrics(limit: 500);
    final payload = rows
        .map(
          (r) => {
            'id': r.id,
            'category': r.category,
            'name': r.name,
            'value': r.value,
            'unit': r.unit,
            'recordedAt': r.recordedAt.toIso8601String(),
          },
        )
        .toList();
    final jsonText = const JsonEncoder.withIndent('  ').convert(payload);
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'saarthi_perf_export.json'));
    await file.writeAsString(jsonText);
    return file.path;
  }
}
