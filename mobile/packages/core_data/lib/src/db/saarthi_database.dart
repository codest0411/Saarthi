import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'saarthi_database.g.dart';

class LedgerEntries extends Table {
  TextColumn get id => text()();
  TextColumn get entryType => text()(); // income, fuel, expense, udhaar_given, udhaar_received
  RealColumn get amount => real()();
  TextColumn get personName => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get rawTranscript => text().withDefault(const Constant(''))();
  TextColumn get language => text().withDefault(const Constant('hi'))();
  RealColumn get confidence => real().withDefault(const Constant(1.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class DuesRecords extends Table {
  TextColumn get personName => text()();
  RealColumn get netBalance => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {personName};
}

class HealthEvents extends Table {
  TextColumn get id => text()();
  TextColumn get faultLabel => text()();
  RealColumn get confidence => real()();
  TextColumn get urgency => text()(); // low, medium, high
  TextColumn get advice => text()();
  RealColumn get latencyMs => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class EngineBaselines extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  TextColumn get embeddingJson => text()();
  IntColumn get sampleRate => integer().withDefault(const Constant(16000))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class RoadEvents extends Table {
  TextColumn get id => text()();
  RealColumn get latRounded => real()();
  RealColumn get lngRounded => real()();
  TextColumn get segmentKey => text()();
  TextColumn get eventType => text()(); // pothole, speed_breaker, rough_patch
  RealColumn get severity => real()();
  RealColumn get speedKmh => real().withDefault(const Constant(0.0))();
  TextColumn get source => text().withDefault(const Constant('imu'))();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class PerfMetrics extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()();
  TextColumn get name => text()();
  RealColumn get value => real()();
  TextColumn get unit => text()();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    LedgerEntries,
    DuesRecords,
    HealthEvents,
    EngineBaselines,
    RoadEvents,
    PerfMetrics,
  ],
)
class SaarthiDatabase extends _$SaarthiDatabase {
  SaarthiDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  Future<List<LedgerEntry>> getRecentLedgerEntries({int limit = 20}) {
    return (select(ledgerEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Stream<List<LedgerEntry>> watchRecentLedgerEntries({int limit = 20}) {
    return (select(ledgerEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<void> insertLedgerEntry(LedgerEntriesCompanion entry) async {
    await into(ledgerEntries).insertOnConflictUpdate(entry);
  }

  Future<void> insertPerfMetric(PerfMetricsCompanion metric) async {
    await into(perfMetrics).insert(metric);
  }

  Future<List<PerfMetric>> getRecentPerfMetrics({int limit = 50}) {
    return (select(perfMetrics)
          ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])
          ..limit(limit))
        .get();
  }

  /// Atomically persists confirmed ledger entries and updates udhaar balances.
  Future<void> saveConfirmedLedgerEntries(
    List<LedgerEntriesCompanion> entries,
  ) async {
    await transaction(() async {
      for (final entry in entries) {
        await into(ledgerEntries).insertOnConflictUpdate(entry);
        final type = entry.entryType.value;
        final person = entry.personName.value?.trim();
        final amount = entry.amount.value;

        if (person != null &&
            person.isNotEmpty &&
            (type == 'udhaar_given' || type == 'udhaar_received')) {
          final delta = type == 'udhaar_given' ? amount : -amount;
          final existing = await (select(duesRecords)
                ..where((t) => t.personName.equals(person)))
              .getSingleOrNull();
          final nextBalance = ((existing?.netBalance ?? 0.0) + delta)
              .clamp(0.0, double.infinity);

          await into(duesRecords).insertOnConflictUpdate(
            DuesRecordsCompanion.insert(
              personName: person,
              netBalance: Value(nextBalance),
              updatedAt: Value(DateTime.now()),
            ),
          );
        }
      }
    });
  }

  Stream<List<DuesRecord>> watchOutstandingDues() {
    return (select(duesRecords)
          ..where((t) => t.netBalance.isBiggerThanValue(0.01))
          ..orderBy([(t) => OrderingTerm.desc(t.netBalance)]))
        .watch();
  }

  Stream<LedgerSummarySnapshot> watchTodaySummary() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    return _watchSummarySince(startOfDay);
  }

  Stream<LedgerSummarySnapshot> watchWeeklySummary() {
    final startOfWeek = DateTime.now().subtract(const Duration(days: 7));
    return _watchSummarySince(startOfWeek);
  }

  Stream<LedgerSummarySnapshot> _watchSummarySince(DateTime since) {
    final entriesStream = (select(ledgerEntries)
          ..where((t) => t.createdAt.isBiggerOrEqualValue(since)))
        .watch();

    return entriesStream.asyncMap((rows) async {
      var income = 0.0;
      var fuel = 0.0;
      var expense = 0.0;
      for (final row in rows) {
        switch (row.entryType) {
          case 'income':
            income += row.amount;
          case 'fuel':
            fuel += row.amount;
          case 'expense':
            expense += row.amount;
        }
      }
      final dues = await (select(duesRecords)
            ..where((t) => t.netBalance.isBiggerThanValue(0.01)))
          .get();
      final pendingUdhaar =
          dues.fold<double>(0.0, (sum, item) => sum + item.netBalance);

      return LedgerSummarySnapshot(
        totalIncome: income,
        totalFuel: fuel,
        totalExpense: expense,
        pendingUdhaar: pendingUdhaar,
        entryCount: rows.length,
      );
    });
  }

  Future<void> saveHealthEvent(HealthEventsCompanion event) async {
    await into(healthEvents).insertOnConflictUpdate(event);
  }

  Stream<HealthEvent?> watchLatestHealthEvent() {
    return (select(healthEvents)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Stream<List<HealthEvent>> watchRecentHealthEvents({int limit = 15}) {
    return (select(healthEvents)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<void> saveEngineBaseline(EngineBaselinesCompanion baseline) async {
    await into(engineBaselines).insertOnConflictUpdate(baseline);
  }

  Future<EngineBaseline?> getLatestEngineBaseline() {
    return (select(engineBaselines)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<EngineBaseline?> watchLatestEngineBaseline() {
    return (select(engineBaselines)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<void> saveRoadEvents(List<RoadEventsCompanion> events) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(roadEvents, events);
    });
  }

  Future<List<RoadEvent>> getUnsyncedRoadEvents({int limit = 100}) {
    return (select(roadEvents)
          ..where((t) => t.synced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)])
          ..limit(limit))
        .get();
  }

  Future<void> markRoadEventsSynced(List<String> ids) async {
    if (ids.isEmpty) return;
    await (update(roadEvents)..where((t) => t.id.isIn(ids))).write(
      const RoadEventsCompanion(synced: Value(true)),
    );
  }

  Stream<List<RoadEvent>> watchRecentRoadEvents({int limit = 40}) {
    return (select(roadEvents)
          ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])
          ..limit(limit))
        .watch();
  }

  Stream<RoadWearSummary> watchRoadWearSummary() {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return (select(roadEvents)
          ..where((t) => t.recordedAt.isBiggerOrEqualValue(since)))
        .watch()
        .map((rows) {
      var potholes = 0;
      var rough = 0;
      var breakers = 0;
      var unsynced = 0;
      var weightedWear = 0.0;

      for (final r in rows) {
        if (!r.synced) unsynced++;
        switch (r.eventType) {
          case 'pothole':
            potholes++;
            weightedWear += r.severity * 6.5;
          case 'speed_breaker':
            breakers++;
            weightedWear += r.severity * 2.0;
          default:
            rough++;
            weightedWear += r.severity * 3.5;
        }
      }

      final wearScore = weightedWear.clamp(0.0, 100.0);
      final roadQuality = rows.isEmpty
          ? 92.0
          : (100.0 - (weightedWear * 0.9)).clamp(15.0, 100.0);

      return RoadWearSummary(
        wearScore: double.parse(wearScore.toStringAsFixed(1)),
        roadQualityScore: double.parse(roadQuality.toStringAsFixed(1)),
        potholeCount: potholes,
        speedBreakerCount: breakers,
        roughPatchCount: rough,
        unsyncedCount: unsynced,
      );
    });
  }
}

class RoadWearSummary {
  const RoadWearSummary({
    this.wearScore = 0,
    this.roadQualityScore = 92,
    this.potholeCount = 0,
    this.speedBreakerCount = 0,
    this.roughPatchCount = 0,
    this.unsyncedCount = 0,
  });

  final double wearScore;
  final double roadQualityScore;
  final int potholeCount;
  final int speedBreakerCount;
  final int roughPatchCount;
  final int unsyncedCount;

  int get totalEvents => potholeCount + speedBreakerCount + roughPatchCount;
}

class LedgerSummarySnapshot {
  const LedgerSummarySnapshot({
    this.totalIncome = 0,
    this.totalFuel = 0,
    this.totalExpense = 0,
    this.pendingUdhaar = 0,
    this.entryCount = 0,
  });

  final double totalIncome;
  final double totalFuel;
  final double totalExpense;
  final double pendingUdhaar;
  final int entryCount;

  double get netEarnings => totalIncome - totalFuel - totalExpense;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'saarthi.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
