import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/device_auth_repository.dart';
import 'config/app_config.dart';
import 'consent/consent_state.dart';
import 'db/saarthi_database.dart';
import 'insights/cross_module_insights.dart';
import 'perf/perf_logger.dart';

/// Must be overridden at app startup with an initialized SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final databaseProvider = Provider<SaarthiDatabase>((ref) {
  final db = SaarthiDatabase();
  ref.onDispose(db.close);
  return db;
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final deviceAuthRepositoryProvider = Provider<DeviceAuthRepository>((ref) {
  return DeviceAuthRepository(
    dio: ref.watch(dioProvider),
    storage: ref.watch(secureStorageProvider),
  );
});

final consentRepositoryProvider = Provider<ConsentRepository>((ref) {
  return ConsentRepository(ref.watch(sharedPreferencesProvider));
});

final consentProvider =
    StateNotifierProvider<ConsentNotifier, ConsentPreferences>((ref) {
  return ConsentNotifier(ref.watch(consentRepositoryProvider));
});

/// Updated by RoadSense GPS stream; used to enforce speed-lock safety across screens.
final vehicleSpeedKmhProvider = StateProvider<double>((ref) => 0.0);

final perfLoggerProvider = Provider<PerfLogger>((ref) {
  return PerfLogger(ref.watch(databaseProvider));
});

final todayLedgerSummaryProvider = StreamProvider<LedgerSummarySnapshot>((ref) {
  return ref.watch(databaseProvider).watchTodaySummary();
});

final weeklyLedgerSummaryProvider =
    StreamProvider<LedgerSummarySnapshot>((ref) {
  return ref.watch(databaseProvider).watchWeeklySummary();
});

final recentLedgerEntriesProvider = StreamProvider<List<LedgerEntry>>((ref) {
  return ref.watch(databaseProvider).watchRecentLedgerEntries(limit: 30);
});

final outstandingDuesProvider = StreamProvider<List<DuesRecord>>((ref) {
  return ref.watch(databaseProvider).watchOutstandingDues();
});

final latestHealthEventProvider = StreamProvider<HealthEvent?>((ref) {
  return ref.watch(databaseProvider).watchLatestHealthEvent();
});

final recentHealthEventsProvider = StreamProvider<List<HealthEvent>>((ref) {
  return ref.watch(databaseProvider).watchRecentHealthEvents(limit: 15);
});

final latestEngineBaselineProvider = StreamProvider<EngineBaseline?>((ref) {
  return ref.watch(databaseProvider).watchLatestEngineBaseline();
});

final recentRoadEventsProvider = StreamProvider<List<RoadEvent>>((ref) {
  return ref.watch(databaseProvider).watchRecentRoadEvents(limit: 40);
});

final roadWearSummaryProvider = StreamProvider<RoadWearSummary>((ref) {
  return ref.watch(databaseProvider).watchRoadWearSummary();
});

/// Tracks shift kilometres from RoadSense events (minimum 18 km shift estimate when demo/events exist).
final trackedKmProvider = Provider<double>((ref) {
  final wear = ref.watch(roadWearSummaryProvider).valueOrNull;
  final today = ref.watch(todayLedgerSummaryProvider).valueOrNull;
  if (wear != null && wear.totalEvents > 0) {
    return (wear.totalEvents * 4.2 + 24.0).clamp(12.0, 220.0);
  }
  if (today != null && today.entryCount > 0) {
    return 42.0;
  }
  return 0.0;
});

final crossModuleInsightsProvider = Provider<CrossModuleInsights>((ref) {
  final today = ref.watch(todayLedgerSummaryProvider).valueOrNull ??
      const LedgerSummarySnapshot();
  final wear = ref.watch(roadWearSummaryProvider).valueOrNull ??
      const RoadWearSummary();
  final latestHealth = ref.watch(latestHealthEventProvider).valueOrNull;
  final healthList =
      ref.watch(recentHealthEventsProvider).valueOrNull ?? const [];
  final trackedKm = ref.watch(trackedKmProvider);

  return CrossModuleInsightsCalculator.compute(
    InsightsInput(
      totalIncome: today.totalIncome,
      totalFuel: today.totalFuel,
      totalRepairAndExpense: today.totalExpense,
      pendingUdhaar: today.pendingUdhaar,
      ledgerEntryCount: today.entryCount,
      trackedKm: trackedKm,
      roadWearScore: wear.wearScore,
      potholeCount: wear.potholeCount,
      latestFaultLabel: latestHealth?.faultLabel ?? 'normal',
      latestFaultUrgency: latestHealth?.urgency ?? 'low',
      healthCheckCount: healthList.length,
    ),
  );
});
