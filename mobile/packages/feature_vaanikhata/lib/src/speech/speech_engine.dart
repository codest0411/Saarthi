import 'package:speech_to_text/speech_to_text.dart';

/// Swappable speech-to-text contract so Android SpeechRecognizer can be
/// replaced by another offline ASR engine without changing UI or parser logic.
abstract class SpeechEngine {
  Future<bool> initialize();

  Future<void> startListening({
    required String languageCode,
    required bool handsFree,
    required void Function(String transcript, bool isFinal) onResult,
    required void Function(String message) onError,
  });

  Future<void> stopListening();

  Future<void> dispose();
}

class AndroidSpeechEngine implements SpeechEngine {
  AndroidSpeechEngine([SpeechToText? stt]) : _stt = stt ?? SpeechToText();

  final SpeechToText _stt;
  bool _initialized = false;

  static const localeMap = <String, String>{
    'hi': 'hi_IN',
    'mr': 'mr_IN',
    'kn': 'kn_IN',
    'en': 'en_IN',
  };

  @override
  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _stt.initialize();
    return _initialized;
  }

  @override
  Future<void> startListening({
    required String languageCode,
    required bool handsFree,
    required void Function(String transcript, bool isFinal) onResult,
    required void Function(String message) onError,
  }) async {
    final ready = await initialize();
    if (!ready) {
      onError(
        'Speech recognition unavailable on this device. Use Demo Mode or type entry.',
      );
      return;
    }

    final localeId = localeMap[languageCode] ?? 'hi_IN';
    await _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenFor: Duration(seconds: handsFree ? 45 : 15),
        pauseFor: Duration(seconds: handsFree ? 4 : 3),
        partialResults: true,
        onDevice: true,
        listenMode:
            handsFree ? ListenMode.dictation : ListenMode.confirmation,
      ),
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
    );
  }

  @override
  Future<void> stopListening() async {
    if (_stt.isListening) {
      await _stt.stop();
    }
  }

  @override
  Future<void> dispose() async {
    await _stt.cancel();
  }
}

class DemoSpeechSample {
  const DemoSpeechSample({
    required this.language,
    required this.label,
    required this.transcript,
  });

  final String language;
  final String label;
  final String transcript;

  static const samples = <DemoSpeechSample>[
    DemoSpeechSample(
      language: 'hi',
      label: 'Hindi: Fuel + Udhaar',
      transcript: 'Aaj 450 ka fuel, Ramesh ne 200 udhaar liya',
    ),
    DemoSpeechSample(
      language: 'hi',
      label: 'Hindi: Earning + Wapas',
      transcript: '2200 trip kamai, Suresh ne 500 udhaar wapas diya',
    ),
    DemoSpeechSample(
      language: 'mr',
      label: 'Marathi: Petrol + Repair',
      transcript: 'इंधन 400 रुपये आणि टायर दुरुस्ती 150',
    ),
    DemoSpeechSample(
      language: 'kn',
      label: 'Kannada: Fuel + Udhaar',
      transcript: 'ಇಂದು 350 ಪೆಟ್ರೋಲ್, ಕಿರಣ್ 250 ಸಾಲ',
    ),
    DemoSpeechSample(
      language: 'en',
      label: 'English: Number Words',
      transcript: 'two thousand trip earning and five hundred diesel',
    ),
  ];
}
