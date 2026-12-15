enum LedgerEntryType {
  income('income', 'Income'),
  fuel('fuel', 'Fuel'),
  expense('expense', 'Expense / Repair'),
  udhaarGiven('udhaar_given', 'Udhaar Given'),
  udhaarReceived('udhaar_received', 'Udhaar Received');

  const LedgerEntryType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static LedgerEntryType fromDb(String value) {
    return LedgerEntryType.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => LedgerEntryType.expense,
    );
  }
}

class ParsedLedgerDraft {
  const ParsedLedgerDraft({
    required this.id,
    required this.type,
    required this.amount,
    required this.note,
    required this.rawTranscript,
    required this.language,
    required this.confidence,
    required this.timestamp,
    this.personName,
    this.source = 'on_device',
  });

  final String id;
  final LedgerEntryType type;
  final double amount;
  final String? personName;
  final String note;
  final String rawTranscript;
  final String language;
  final double confidence;
  final String source;
  final DateTime timestamp;

  ParsedLedgerDraft copyWith({
    LedgerEntryType? type,
    double? amount,
    String? personName,
    bool clearPerson = false,
    String? note,
    double? confidence,
    String? source,
  }) {
    return ParsedLedgerDraft(
      id: id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      personName: clearPerson ? null : (personName ?? this.personName),
      note: note ?? this.note,
      rawTranscript: rawTranscript,
      language: language,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      timestamp: timestamp,
    );
  }
}
