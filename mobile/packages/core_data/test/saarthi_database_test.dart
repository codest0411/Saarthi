import 'package:core_data/core_data.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SaarthiDatabase inserts and reads ledger and perf records', () async {
    final db = SaarthiDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db.insertLedgerEntry(
      LedgerEntriesCompanion.insert(
        id: 'entry-1',
        entryType: 'fuel',
        amount: 450,
        note: const Value('CNG refill'),
      ),
    );

    final entries = await db.getRecentLedgerEntries();
    expect(entries, hasLength(1));
    expect(entries.first.amount, 450);
    expect(entries.first.entryType, 'fuel');

    await db.insertPerfMetric(
      PerfMetricsCompanion.insert(
        category: 'startup',
        name: 'cold_start',
        value: 820,
        unit: 'ms',
      ),
    );

    final metrics = await db.getRecentPerfMetrics();
    expect(metrics, hasLength(1));
    expect(metrics.first.name, 'cold_start');
  });
}
