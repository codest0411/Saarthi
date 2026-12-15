import 'dart:convert';
import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/saarthi_database.dart';

/// Records inference latency, RSS memory, and battery telemetry to Drift and JSONL export.
class PerfLogger {
  PerfLogger(this._db);

  final SaarthiDatabase _db;
  final Battery _battery = Battery();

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

  Future<int?> logBatterySnapshot(String tag) async {
    try {
      final level = await _battery.batteryLevel;
      await logMetric(
        category: 'battery',
        name: tag,
        value: level.toDouble(),
        unit: '%',
      );
      return level;
    } catch (_) {
      return null;
    }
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
