import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hidden performance instrumentation screen for latency, memory, and battery export.
class PerfScreen extends ConsumerStatefulWidget {
  const PerfScreen({super.key});

  @override
  ConsumerState<PerfScreen> createState() => _PerfScreenState();
}

class _PerfScreenState extends ConsumerState<PerfScreen> {
  List<PerfMetric> _metrics = const [];
  String? _exportPath;
  int? _batteryLevel;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    final db = ref.read(databaseProvider);
    final rows = await db.getRecentPerfMetrics(limit: 50);
    if (mounted) {
      setState(() => _metrics = rows);
    }
  }

  Future<void> _captureSnapshotAndExport() async {
    final logger = ref.read(perfLoggerProvider);
    await logger.logMemorySnapshot('manual_snapshot');
    final battery = await logger.logBatterySnapshot('manual_battery');
    final path = await logger.exportMetricsJson();
    await _loadMetrics();
    if (mounted) {
      setState(() {
        _batteryLevel = battery;
        _exportPath = path;
      });
    }
  }

  double? _latestValue(String name) {
    for (final m in _metrics) {
      if (m.name == name) return m.value;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final coldStart = _latestValue('cold_start_ms');
    final echoMs = _latestValue('echoguard_inference_ms');
    final rssMb = _latestValue('manual_snapshot') ?? _latestValue('startup_rss');

    return Scaffold(
      appBar: AppBar(title: const Text('Saarthi Perf Telemetry')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlanceCard(
            title: 'EchoGuard Inference Latency',
            value: echoMs == null ? 'Not measured yet' : '${echoMs.toStringAsFixed(1)} ms',
            subtitle: 'Target: < 100 ms per 4s audio window',
            icon: Icons.timer_outlined,
            accentColor: (echoMs ?? 0) < 100
                ? SaarthiTheme.healthyGreen
                : SaarthiTheme.dangerRed,
            badgeText: (echoMs ?? 0) < 100 ? 'ON TARGET' : 'CHECK',
          ),
          GlanceCard(
            title: 'Cold Start & Memory RSS',
            value:
                '${coldStart?.toStringAsFixed(0) ?? "--"} ms • ${rssMb?.toStringAsFixed(1) ?? "--"} MB',
            subtitle:
                'Target: < 2000 ms cold start • Battery: ${_batteryLevel ?? "--"}%',
            icon: Icons.memory_rounded,
            accentColor: SaarthiTheme.tealSecondary,
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _captureSnapshotAndExport,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Capture Memory/Battery & Export JSON'),
          ),
          if (_exportPath != null) ...[
            const SizedBox(height: 10),
            Text('Exported to: $_exportPath'),
          ],
          const SizedBox(height: 16),
          Text(
            'Recent Measurements (${_metrics.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_metrics.isEmpty)
            const Text('No metrics recorded yet.')
          else
            ..._metrics.map(
              (m) => ListTile(
                dense: true,
                title: Text('${m.category}: ${m.name}'),
                subtitle: Text(m.recordedAt.toIso8601String()),
                trailing: Text(
                  '${m.value.toStringAsFixed(1)} ${m.unit}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
