import 'dart:convert';
import 'dart:typed_data';

import 'package:core_data/core_data.dart';
import 'package:dio/dio.dart';
import 'package:ml/ml.dart';

import 'audio_capture_service.dart';

/// Consent-gated upload of labelled engine audio samples to Cloudflare R2.
class EchoGuardCloudService {
  EchoGuardCloudService({
    required Dio dio,
    required DeviceAuthRepository authRepo,
  })  : _dio = dio,
        _authRepo = authRepo;

  final Dio _dio;
  final DeviceAuthRepository _authRepo;

  Future<String?> uploadLabelledSample({
    required Float32List pcmSamples,
    required EchoGuardLabel label,
  }) async {
    final token = await _authRepo.ensureRemoteToken();
    if (token == null) return null;

    final wavBytes = AudioCaptureService.encodePcm16Wav(pcmSamples);
    final b64 = base64Encode(wavBytes);

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/audio-sample',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'label': label.id,
          'vehicleType': 'auto_rickshaw',
          'sampleRate': AudioSpectrogramConfig.sampleRateHz,
          'durationMs': AudioSpectrogramConfig.windowSeconds * 1000,
          'consentGranted': true,
          'audioBase64': b64,
        },
      );
      return res.data?['objectKey'] as String?;
    } on DioException {
      return null;
    }
  }
}
