import 'package:core_data/core_data.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/ledger_draft.dart';
import 'parser/vaani_parser.dart';
import 'services/reminder_launcher.dart';
import 'services/vaani_cloud_service.dart';
import 'speech/speech_engine.dart';

class VaaniState {
  const VaaniState({
    this.selectedLanguage = 'hi',
    this.handsFree = false,
    this.isListening = false,
    this.isRefiningWithAi = false,
    this.liveTranscript = '',
    this.drafts = const [],
    this.statusMessage,
    this.weeklySummaryText,
  });

  final String selectedLanguage;
  final bool handsFree;
  final bool isListening;
  final bool isRefiningWithAi;
  final String liveTranscript;
  final List<ParsedLedgerDraft> drafts;
  final String? statusMessage;
  final String? weeklySummaryText;

  VaaniState copyWith({
    String? selectedLanguage,
    bool? handsFree,
    bool? isListening,
    bool? isRefiningWithAi,
    String? liveTranscript,
    List<ParsedLedgerDraft>? drafts,
    String? statusMessage,
    bool clearStatus = false,
    String? weeklySummaryText,
  }) {
    return VaaniState(
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      handsFree: handsFree ?? this.handsFree,
      isListening: isListening ?? this.isListening,
      isRefiningWithAi: isRefiningWithAi ?? this.isRefiningWithAi,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      drafts: drafts ?? this.drafts,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      weeklySummaryText: weeklySummaryText ?? this.weeklySummaryText,
    );
  }
}

final speechEngineProvider = Provider<SpeechEngine>((ref) {
  final engine = AndroidSpeechEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final vaaniCloudServiceProvider = Provider<VaaniCloudService>((ref) {
  return VaaniCloudService(
    dio: ref.watch(dioProvider),
    authRepo: ref.watch(deviceAuthRepositoryProvider),
  );
});

final vaaniControllerProvider =
    StateNotifierProvider<VaaniController, VaaniState>((ref) {
  return VaaniController(
    ref: ref,
    parser: VaaniParser(),
    speechEngine: ref.watch(speechEngineProvider),
    cloudService: ref.watch(vaaniCloudServiceProvider),
  );
});

class VaaniController extends StateNotifier<VaaniState> {
  VaaniController({
    required Ref ref,
    required VaaniParser parser,
    required SpeechEngine speechEngine,
    required VaaniCloudService cloudService,
  })  : _ref = ref,
        _parser = parser,
        _speechEngine = speechEngine,
        _cloudService = cloudService,
        super(const VaaniState());

  final Ref _ref;
  final VaaniParser _parser;
  final SpeechEngine _speechEngine;
  final VaaniCloudService _cloudService;

  void setLanguage(String code) {
    state = state.copyWith(selectedLanguage: code, clearStatus: true);
  }

  void toggleHandsFree(bool enabled) {
    state = state.copyWith(handsFree: enabled);
  }

  Future<void> toggleListening() async {
    if (state.isListening) {
      await _speechEngine.stopListening();
      state = state.copyWith(isListening: false);
      if (state.liveTranscript.trim().isNotEmpty) {
        await parseTranscript(state.liveTranscript);
      }
      return;
    }

    final consent = _ref.read(consentProvider);
    if (!consent.micEnabled && !consent.demoMode) {
      state = state.copyWith(
        statusMessage:
            'Microphone permission is off. Enable it in Privacy or turn on Demo Mode.',
      );
      return;
    }

    if (consent.demoMode) {
      final sample = DemoSpeechSample.samples.firstWhere(
        (s) => s.language == state.selectedLanguage,
        orElse: () => DemoSpeechSample.samples.first,
      );
      await parseTranscript(sample.transcript);
      return;
    }

    state = state.copyWith(isListening: true, clearStatus: true);
    await _speechEngine.startListening(
      languageCode: state.selectedLanguage,
      handsFree: state.handsFree,
      onResult: (transcript, isFinal) {
        state = state.copyWith(liveTranscript: transcript);
        if (isFinal) {
          state = state.copyWith(isListening: false);
          parseTranscript(transcript);
        }
      },
      onError: (msg) {
        state = state.copyWith(isListening: false, statusMessage: msg);
      },
    );
  }

  Future<void> parseTranscript(
    String transcript, {
    bool forceCloud = false,
  }) async {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) return;

    final localDrafts = _parser.parseUtterance(
      trimmed,
      language: state.selectedLanguage,
    );

    state = state.copyWith(
      liveTranscript: trimmed,
      drafts: localDrafts,
      clearStatus: true,
    );

    final needsCloud = forceCloud ||
        localDrafts.any(
          (d) => d.confidence < VaaniParser.cloudFallbackThreshold,
        );
    final consent = _ref.read(consentProvider);

    if (needsCloud && consent.cloudSyncEnabled) {
      state = state.copyWith(isRefiningWithAi: true);
      final cloudDrafts = await _cloudService.parseViaCloud(
        transcript: trimmed,
        language: state.selectedLanguage,
      );
      if (cloudDrafts != null && cloudDrafts.isNotEmpty) {
        state = state.copyWith(
          drafts: cloudDrafts,
          isRefiningWithAi: false,
          statusMessage: 'Refined with Workers AI fallback',
        );
      } else {
        state = state.copyWith(isRefiningWithAi: false);
      }
    }
  }

  void updateDraft(int index, ParsedLedgerDraft updated) {
    if (index < 0 || index >= state.drafts.length) return;
    final copy = [...state.drafts];
    copy[index] = updated;
    state = state.copyWith(drafts: copy);
  }

  void removeDraft(int index) {
    if (index < 0 || index >= state.drafts.length) return;
    final copy = [...state.drafts]..removeAt(index);
    state = state.copyWith(drafts: copy);
  }

  Future<int> confirmAndSaveDrafts() async {
    final validDrafts = state.drafts.where((d) => d.amount > 0).toList();
    if (validDrafts.isEmpty) {
      state = state.copyWith(
        statusMessage: 'Enter an amount greater than 0 before saving.',
      );
      return 0;
    }

    final db = _ref.read(databaseProvider);
    final companions = validDrafts
        .map(
          (d) => LedgerEntriesCompanion.insert(
            id: d.id,
            entryType: d.type.dbValue,
            amount: d.amount,
            personName: Value(d.personName),
            note: Value(d.note),
            rawTranscript: Value(d.rawTranscript),
            language: Value(d.language),
            confidence: Value(d.confidence),
            createdAt: Value(d.timestamp),
          ),
        )
        .toList();

    await db.saveConfirmedLedgerEntries(companions);
    state = state.copyWith(
      drafts: const [],
      liveTranscript: '',
      statusMessage: 'Saved ${companions.length} ledger entry(s) locally.',
    );
    return companions.length;
  }

  Future<void> settleDue(String personName, double amount) async {
    final db = _ref.read(databaseProvider);
    final now = DateTime.now();
    await db.saveConfirmedLedgerEntries([
      LedgerEntriesCompanion.insert(
        id: 'vk_settle_${now.microsecondsSinceEpoch}',
        entryType: LedgerEntryType.udhaarReceived.dbValue,
        amount: amount,
        personName: Value(personName),
        note: Value('Udhaar settled by $personName'),
        rawTranscript: const Value('manual_settle'),
        language: Value(state.selectedLanguage),
        confidence: const Value(1.0),
        createdAt: Value(now),
      ),
    ]);
  }

  Future<void> generateWeeklySummary(LedgerSummarySnapshot weekly) async {
    final consent = _ref.read(consentProvider);
    String? message;
    if (consent.cloudSyncEnabled) {
      message = await _cloudService.fetchWeeklySummary(
        weekly: weekly,
        language: state.selectedLanguage,
      );
    }
    message ??=
        'Last 7 days: ₹${weekly.totalIncome.round()} earned, ₹${(weekly.totalFuel + weekly.totalExpense).round()} spent, net ₹${weekly.netEarnings.round()}, pending dues ₹${weekly.pendingUdhaar.round()}.';
    state = state.copyWith(weeklySummaryText: message);
  }

  Future<bool> sendReminder({
    required DuesRecord due,
    required bool viaWhatsApp,
  }) async {
    final consent = _ref.read(consentProvider);
    String? message;
    if (consent.cloudSyncEnabled) {
      message = await _cloudService.fetchReminderMessage(
        personName: due.personName,
        amountDue: due.netBalance,
        language: state.selectedLanguage,
      );
    }
    message ??= ReminderLauncher.buildLocalReminder(
      personName: due.personName,
      amountDue: due.netBalance,
      language: state.selectedLanguage,
    );

    return viaWhatsApp
        ? ReminderLauncher.openWhatsApp(message)
        : ReminderLauncher.openSms(message);
  }
}
