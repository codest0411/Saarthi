import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/ledger_draft.dart';
import 'providers.dart';
import 'speech/speech_engine.dart';

/// Voice-first multilingual ledger, one-tap confirm/edit, and dues reminder screen.
class VaaniKhataScreen extends ConsumerStatefulWidget {
  const VaaniKhataScreen({super.key});

  @override
  ConsumerState<VaaniKhataScreen> createState() => _VaaniKhataScreenState();
}

class _VaaniKhataScreenState extends ConsumerState<VaaniKhataScreen> {
  final _manualController = TextEditingController();

  static const _languages = [
    ('hi', 'हिन्दी'),
    ('mr', 'मराठी'),
    ('kn', 'ಕನ್ನಡ'),
    ('en', 'English'),
  ];

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vaaniControllerProvider);
    final ctrl = ref.read(vaaniControllerProvider.notifier);
    final consent = ref.watch(consentProvider);
    final speedKmh = ref.watch(vehicleSpeedKmhProvider);
    final isDrivingLocked = speedKmh > 10.0;
    final todayAsync = ref.watch(todayLedgerSummaryProvider);
    final weeklyAsync = ref.watch(weeklyLedgerSummaryProvider);
    final duesAsync = ref.watch(outstandingDuesProvider);
    final entriesAsync = ref.watch(recentLedgerEntriesProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isDrivingLocked) ...[
          SafetyLockBanner(speedKmh: speedKmh),
          const SizedBox(height: 10),
        ],
        todayAsync.when(
          data: (today) => GlanceCard(
            title: 'Today’s Khata (${today.entryCount} entries)',
            value: '₹${today.netEarnings.round()} net',
            subtitle:
                'Earned ₹${today.totalIncome.round()} • Fuel ₹${today.totalFuel.round()} • Other ₹${today.totalExpense.round()}',
            icon: Icons.account_balance_wallet_rounded,
            accentColor: SaarthiTheme.healthyGreen,
            badgeText: 'Dues ₹${today.pendingUdhaar.round()}',
          ),
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Summary error: $e'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: _languages.map((lang) {
            final selected = state.selectedLanguage == lang.$1;
            return ChoiceChip(
              label: Text(lang.$2),
              selected: selected,
              onSelected: (_) => ctrl.setLanguage(lang.$1),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hands-free continuous listening'),
          subtitle: const Text('Auto-parses when you pause speaking'),
          value: state.handsFree,
          onChanged: ctrl.toggleHandsFree,
        ),
        VoiceActionButton(
          label: state.isListening
              ? 'Listening... Tap to Stop'
              : (consent.demoMode
                  ? 'Speak Demo Voice Entry'
                  : 'Tap to Speak Ledger Entry'),
          icon: state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
          isActive: state.isListening,
          onPressed: ctrl.toggleListening,
        ),
        if (consent.demoMode) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DemoSpeechSample.samples.map((sample) {
              return ActionChip(
                avatar: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(sample.label),
                onPressed: () {
                  ctrl.setLanguage(sample.language);
                  _manualController.text = sample.transcript;
                  ctrl.parseTranscript(sample.transcript);
                },
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manualController,
                enabled: !isDrivingLocked,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Type or edit transcript (when parked)',
                  hintText: 'Aaj 450 ka fuel, Ramesh ne 200 udhaar liya',
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 56,
              width: 96,
              child: FilledButton(
                onPressed: isDrivingLocked
                    ? null
                    : () => ctrl.parseTranscript(_manualController.text),
                child: const Text('Parse'),
              ),
            ),
          ],
        ),
        if (state.statusMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            state.statusMessage!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (state.isRefiningWithAi) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        if (state.drafts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Confirm Parsed Entries (${state.drafts.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (consent.cloudSyncEnabled)
                TextButton.icon(
                  onPressed: () => ctrl.parseTranscript(
                    state.liveTranscript,
                    forceCloud: true,
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('AI Parse'),
                ),
            ],
          ),
          ...state.drafts.asMap().entries.map((item) {
            final idx = item.key;
            final draft = item.value;
            return _DraftReviewCard(
              draft: draft,
              onEdit: () => _showEditDialog(context, idx, draft, ctrl),
              onDiscard: () => ctrl.removeDraft(idx),
            );
          }),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () async {
              final count = await ctrl.confirmAndSaveDrafts();
              if (count > 0) _manualController.clear();
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('One-Tap Confirm & Save All'),
          ),
        ],
        const SizedBox(height: 20),
        weeklyAsync.when(
          data: (weekly) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Weekly Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () => ctrl.generateWeeklySummary(weekly),
                        child: const Text('Refresh'),
                      ),
                    ],
                  ),
                  Text(
                    state.weeklySummaryText ??
                        '7-day net ₹${weekly.netEarnings.round()} across ${weekly.entryCount} entries.',
                  ),
                ],
              ),
            ),
          ),
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 16),
        Text(
          'Udhaar / Dues Tracker',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        duesAsync.when(
          data: (dues) {
            if (dues.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('No pending udhaar dues.'),
                ),
              );
            }
            return Column(
              children: dues.map((due) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              due.personName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '₹${due.netBalance.round()}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: SaarthiTheme.dangerRed),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => ctrl.sendReminder(
                                due: due,
                                viaWhatsApp: true,
                              ),
                              icon: const Icon(Icons.chat_outlined, size: 18),
                              label: const Text('WhatsApp'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => ctrl.sendReminder(
                                due: due,
                                viaWhatsApp: false,
                              ),
                              icon: const Icon(Icons.sms_outlined, size: 18),
                              label: const Text('SMS'),
                            ),
                            FilledButton.tonal(
                              onPressed: () =>
                                  ctrl.settleDue(due.personName, due.netBalance),
                              child: const Text('Mark Paid'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Text('Dues error: $e'),
        ),
        const SizedBox(height: 16),
        Text(
          'Recent Entries',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        entriesAsync.when(
          data: (entries) {
            if (entries.isEmpty) {
              return const Text('No saved entries yet.');
            }
            return Column(
              children: entries.map((e) {
                final type = LedgerEntryType.fromDb(e.entryType);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Text(type.label[0]),
                  ),
                  title: Text(
                    '${type.label}${e.personName != null ? " • ${e.personName}" : ""}',
                  ),
                  subtitle: Text(e.note),
                  trailing: Text(
                    '₹${e.amount.round()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Text('Ledger error: $e'),
        ),
      ],
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    int index,
    ParsedLedgerDraft draft,
    VaaniController ctrl,
  ) async {
    var selectedType = draft.type;
    final amountCtrl =
        TextEditingController(text: draft.amount.toStringAsFixed(0));
    final personCtrl = TextEditingController(text: draft.personName ?? '');
    final noteCtrl = TextEditingController(text: draft.note);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Parsed Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<LedgerEntryType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: LedgerEntryType.values
                      .map(
                        (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedType = v);
                  },
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₹)'),
                ),
                TextField(
                  controller: personCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Person (for udhaar)'),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final person = personCtrl.text.trim();
                ctrl.updateDraft(
                  index,
                  draft.copyWith(
                    type: selectedType,
                    amount: amount,
                    personName: person.isEmpty ? null : person,
                    clearPerson: person.isEmpty,
                    note: noteCtrl.text.trim(),
                    confidence: 1.0,
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftReviewCard extends StatelessWidget {
  const _DraftReviewCard({
    required this.draft,
    required this.onEdit,
    required this.onDiscard,
  });

  final ParsedLedgerDraft draft;
  final VoidCallback onEdit;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final pct = (draft.confidence * 100).round();
    return Card(
      child: ListTile(
        title: Text(
          '${draft.type.label}: ₹${draft.amount.round()}${draft.personName != null ? " (${draft.personName})" : ""}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${draft.note}\nConfidence: $pct% • ${draft.source}'),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit entry',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Remove entry',
              icon: const Icon(Icons.close_rounded),
              onPressed: onDiscard,
            ),
          ],
        ),
      ),
    );
  }
}
