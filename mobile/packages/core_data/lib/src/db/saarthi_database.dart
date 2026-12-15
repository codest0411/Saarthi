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
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'saarthi.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
