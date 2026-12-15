import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

/// Issues and caches an anonymous device-bound token for optional cloud endpoints.
class DeviceAuthRepository {
  DeviceAuthRepository({
    required Dio dio,
    required FlutterSecureStorage storage,
  })  : _dio = dio,
        _storage = storage;

  factory DeviceAuthRepository.withDefaultStorage(Dio dio) {
    return DeviceAuthRepository(
      dio: dio,
      storage: const FlutterSecureStorage(),
    );
  }

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _kDeviceIdKey = 'saarthi_device_id';
  static const _kTokenKey = 'saarthi_device_token';

  Future<String> getOrCreateLocalDeviceId() async {
    final existing = await _storage.read(key: _kDeviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = _generatePseudoUuid();
    await _storage.write(key: _kDeviceIdKey, value: generated);
    return generated;
  }

  Future<String?> getCachedToken() => _storage.read(key: _kTokenKey);

  /// Registers the anonymous device ID with the Worker when cloud sync is opted in.
  Future<String?> ensureRemoteToken() async {
    final cached = await getCachedToken();
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final deviceId = await getOrCreateLocalDeviceId();
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/device',
        data: {
          'deviceId': deviceId,
          'platform': 'android',
          'appVersion': AppConfig.appVersion,
        },
      );
      final token = response.data?['token'] as String?;
      if (token != null && token.isNotEmpty) {
        await _storage.write(key: _kTokenKey, value: token);
      }
      return token;
    } on DioException {
      // Offline-first: cloud auth failure never blocks local operation.
      return null;
    }
  }

  String _generatePseudoUuid() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
