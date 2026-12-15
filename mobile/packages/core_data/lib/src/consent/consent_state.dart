import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Explicit opt-in consent flags plus Demo Mode toggle.
class ConsentPreferences {
  const ConsentPreferences({
    this.onboardingCompleted = false,
    this.micEnabled = false,
    this.locationEnabled = false,
    this.cameraEnabled = false,
    this.cloudSyncEnabled = false,
    this.audioSampleUploadEnabled = false,
    this.demoMode = false,
  });

  final bool onboardingCompleted;
  final bool micEnabled;
  final bool locationEnabled;
  final bool cameraEnabled;
  final bool cloudSyncEnabled;
  final bool audioSampleUploadEnabled;
  final bool demoMode;

  ConsentPreferences copyWith({
    bool? onboardingCompleted,
    bool? micEnabled,
    bool? locationEnabled,
    bool? cameraEnabled,
    bool? cloudSyncEnabled,
    bool? audioSampleUploadEnabled,
    bool? demoMode,
  }) {
    return ConsentPreferences(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      micEnabled: micEnabled ?? this.micEnabled,
      locationEnabled: locationEnabled ?? this.locationEnabled,
      cameraEnabled: cameraEnabled ?? this.cameraEnabled,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
      audioSampleUploadEnabled:
          audioSampleUploadEnabled ?? this.audioSampleUploadEnabled,
      demoMode: demoMode ?? this.demoMode,
    );
  }
}

class ConsentRepository {
  ConsentRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kOnboarding = 'consent_onboarding_completed';
  static const _kMic = 'consent_mic';
  static const _kLocation = 'consent_location';
  static const _kCamera = 'consent_camera';
  static const _kCloudSync = 'consent_cloud_sync';
  static const _kAudioUpload = 'consent_audio_upload';
  static const _kDemoMode = 'app_demo_mode';

  ConsentPreferences load() {
    return ConsentPreferences(
      onboardingCompleted: _prefs.getBool(_kOnboarding) ?? false,
      micEnabled: _prefs.getBool(_kMic) ?? false,
      locationEnabled: _prefs.getBool(_kLocation) ?? false,
      cameraEnabled: _prefs.getBool(_kCamera) ?? false,
      cloudSyncEnabled: _prefs.getBool(_kCloudSync) ?? false,
      audioSampleUploadEnabled: _prefs.getBool(_kAudioUpload) ?? false,
      demoMode: _prefs.getBool(_kDemoMode) ?? false,
    );
  }

  Future<void> save(ConsentPreferences value) async {
    await _prefs.setBool(_kOnboarding, value.onboardingCompleted);
    await _prefs.setBool(_kMic, value.micEnabled);
    await _prefs.setBool(_kLocation, value.locationEnabled);
    await _prefs.setBool(_kCamera, value.cameraEnabled);
    await _prefs.setBool(_kCloudSync, value.cloudSyncEnabled);
    await _prefs.setBool(_kAudioUpload, value.audioSampleUploadEnabled);
    await _prefs.setBool(_kDemoMode, value.demoMode);
  }
}

class ConsentNotifier extends StateNotifier<ConsentPreferences> {
  ConsentNotifier(this._repo) : super(_repo.load());

  final ConsentRepository _repo;

  Future<void> update(ConsentPreferences next) async {
    state = next;
    await _repo.save(next);
  }

  Future<void> toggleDemoMode() async {
    await update(state.copyWith(demoMode: !state.demoMode));
  }
}
