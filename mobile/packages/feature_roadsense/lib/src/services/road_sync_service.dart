import 'package:core_data/core_data.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

const String roadSyncTaskName = 'saarthi_road_events_sync';

@pragma('vm:entry-point')
void roadSenseWorkCallback() {
  Workmanager().executeTask((task, inputData) async {
    if (task != roadSyncTaskName) return true;
    final prefs = await SharedPreferences.getInstance();
    final consent = ConsentRepository(prefs).load();
    if (!consent.cloudSyncEnabled) return true;

    final db = SaarthiDatabase();
    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );
      final auth = DeviceAuthRepository.withDefaultStorage(dio);
      final service = RoadSyncService(db: db, dio: dio, authRepo: auth);
      await service.syncPendingEvents();
    } finally {
      await db.close();
    }
    return true;
  });
}

class RoadSyncService {
  RoadSyncService({
    required SaarthiDatabase db,
    required Dio dio,
    required DeviceAuthRepository authRepo,
  })  : _db = db,
        _dio = dio,
        _authRepo = authRepo;

  final SaarthiDatabase _db;
  final Dio _dio;
  final DeviceAuthRepository _authRepo;

  Future<void> schedulePeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      'saarthi-road-sync-periodic',
      roadSyncTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }

  Future<int> syncPendingEvents() async {
    final pending = await _db.getUnsyncedRoadEvents(limit: 100);
    if (pending.isEmpty) return 0;

    final token = await _authRepo.ensureRemoteToken();
    if (token == null) return 0;

    try {
      await _dio.post<Map<String, dynamic>>(
        '/v1/events/road',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'events': pending
              .map(
                (e) => {
                  'id': e.id,
                  'latRounded': e.latRounded,
                  'lngRounded': e.lngRounded,
                  'eventType': e.eventType,
                  'severity': e.severity,
                  'speedKmh': e.speedKmh,
                  'source': e.source,
                  'recordedAt': e.recordedAt.toUtc().toIso8601String(),
                },
              )
              .toList(),
        },
      );

      await _db.markRoadEventsSynced(pending.map((e) => e.id).toList());
      return pending.length;
    } on DioException {
      return 0;
    }
  }
}
