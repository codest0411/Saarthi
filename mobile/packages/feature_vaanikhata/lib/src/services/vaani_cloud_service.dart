import 'package:core_data/core_data.dart';
import 'package:dio/dio.dart';

import '../models/ledger_draft.dart';

/// Optional Workers AI fallback client for messy ledger transcripts & summaries.
/// All methods return null cleanly when offline so local UX is never blocked.
class VaaniCloudService {
  VaaniCloudService({
    required Dio dio,
    required DeviceAuthRepository authRepo,
  })  : _dio = dio,
        _authRepo = authRepo;

  final Dio _dio;
  final DeviceAuthRepository _authRepo;

  Future<List<ParsedLedgerDraft>?> parseViaCloud({
    required String transcript,
    required String language,
  }) async {
    final token = await _authRepo.ensureRemoteToken();
    if (token == null) return null;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/parse',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'text': transcript,
          'language': language,
        },
      );
      final rawList = response.data?['entries'] as List<dynamic>?;
      if (rawList == null || rawList.isEmpty) return null;

      final now = DateTime.now();
      return rawList.asMap().entries.map((item) {
        final map = item.value as Map<String, dynamic>;
        return ParsedLedgerDraft(
          id: 'vk_ai_${now.microsecondsSinceEpoch}_${item.key}',
          type: LedgerEntryType.fromDb(map['type'] as String? ?? 'expense'),
          amount: (map['amount'] as num?)?.toDouble() ?? 0,
          personName: map['person'] as String?,
          note: (map['note'] as String?) ?? transcript,
          rawTranscript: transcript,
          language: language,
          confidence: (map['confidence'] as num?)?.toDouble() ?? 0.8,
          source: 'workers_ai',
          timestamp: now,
        );
      }).toList();
    } on DioException {
      return null;
    }
  }

  Future<String?> fetchWeeklySummary({
    required LedgerSummarySnapshot weekly,
    required String language,
  }) async {
    final token = await _authRepo.ensureRemoteToken();
    if (token == null) return null;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/summary',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'mode': 'weekly_summary',
          'language': language,
          'totalIncome': weekly.totalIncome,
          'totalFuel': weekly.totalFuel,
          'totalRepair': weekly.totalExpense,
          'pendingUdhaar': weekly.pendingUdhaar,
        },
      );
      return response.data?['message'] as String?;
    } on DioException {
      return null;
    }
  }

  Future<String?> fetchReminderMessage({
    required String personName,
    required double amountDue,
    required String language,
  }) async {
    final token = await _authRepo.ensureRemoteToken();
    if (token == null) return null;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/summary',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'mode': 'udhaar_reminder',
          'language': language,
          'personName': personName,
          'amountDue': amountDue,
        },
      );
      return response.data?['message'] as String?;
    } on DioException {
      return null;
    }
  }
}
