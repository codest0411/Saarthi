import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/device_auth_repository.dart';
import 'config/app_config.dart';
import 'consent/consent_state.dart';
import 'db/saarthi_database.dart';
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
