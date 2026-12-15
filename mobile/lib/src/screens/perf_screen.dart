import 'package:core_data/core_data.dart';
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

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    final db = ref.read(databaseProvider);
    final rows = await db.getRecentPerfMetrics(limit: 40);
    if (mounted) {
      setState(() => _metrics = rows);
    }
  }

  Future<void> _captureSnapshotAndExport() async {
    final logger = ref.read(perfLoggerProvider);
    await logger.logMemorySnapshot('manual_snapshot');
    final path = await logger.exportMetricsJson();
    await _loadMetrics();
    if (mounted) {
      setState(() => _exportPath = path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saarthi Perf Telemetry')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: _captureSnapshotAndExport,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Capture Memory & Export JSON'),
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
