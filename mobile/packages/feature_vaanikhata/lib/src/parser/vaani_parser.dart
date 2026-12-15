import 'dart:math';

import '../models/ledger_draft.dart';

/// Deterministic multilingual parser supporting Hindi, Marathi, Kannada, and English.
/// Pure Dart implementation so it runs with zero network and low latency on-device.
class VaaniParser {
  static const double cloudFallbackThreshold = 0.65;

  static final _clauseSplitter = RegExp(
    r'[,;\n]+|\s+(?:aur|and|ani|va|ಮತ್ತು|आणि|और)\s+',
    caseSensitive: false,
  );

  static final _digitAmountRegex = RegExp(r'(?:₹|rs\.?|inr)?\s*(\d[\d,]*(?:\.\d+)?)', caseSensitive: false);

  static const _stopWords = <String>{
    'aaj',
    'today',
    'kal',
    'abhi',
    'subah',
    'shaam',
    'raat',
    'indu',
    'ivattu',
    'aajacha',
    'udhaar',
    'udhar',
    'udhari',
    'fuel',
    'petrol',
    'diesel',
    'cng',
    'trip',
    'bhada',
    'repair',
    'expense',
    'kharcha',
    'rupees',
    'rupaye',
    'rs',
    'ka',
    'ki',
    'ke',
    'ne',
    'la',
    'ge',
    'ko',
    'se',
    'mein',
    'for',
    'from',
    'to',
    'by',
  };

  static const _numberWords = <String, int>{
    // English
    'zero': 0,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    // Hindi / Marathi
    'ek': 1,
    'do': 2,
    'don': 2,
    'teen': 3,
    'char': 4,
    'paanch': 5,
    'panch': 5,
    'chhe': 6,
    'saha': 6,
    'saat': 7,
    'aath': 8,
    'nau': 9,
    'das': 10,
    'daha': 10,
    'bees': 20,
    'vis': 20,
    'tees': 30,
    'chalis': 40,
    'pachas': 50,
    'pannas': 50,
    'saath': 60,
    'sattar': 70,
    'assi': 80,
    'nabbe': 90,
    // Kannada transliteration
    'ondu': 1,
    'eradu': 2,
    'mooru': 3,
    'naalku': 4,
    'aidu': 5,
    'aaru': 6,
    'elu': 7,
    'entu': 8,
    'ombattu': 9,
    'hattu': 10,
    'ippattu': 20,
    'muvattu': 30,
    'nalavattu': 40,
    'aivattu': 50,
  };

  static const _multipliers = <String, int>{
    'hundred': 100,
    'sau': 100,
    'shambhar': 100,
    'she': 100,
    'nooru': 100,
    'thousand': 1000,
    'hazaar': 1000,
    'hajar': 1000,
    'saavira': 1000,
  };

  List<ParsedLedgerDraft> parseUtterance(
    String transcript, {
    String language = 'hi',
    DateTime? now,
  }) {
    final cleaned = transcript.trim();
    if (cleaned.isEmpty) return const [];

    final timestamp = now ?? DateTime.now();
    final clauses = cleaned
        .split(_clauseSplitter)
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();

    final results = <ParsedLedgerDraft>[];
    for (var i = 0; i < clauses.length; i++) {
      final draft = _parseClause(
        clauses[i],
        index: i,
        rawTranscript: cleaned,
        language: language,
        timestamp: timestamp,
      );
      if (draft != null) {
        results.add(draft);
      }
    }

    if (results.isEmpty) {
      results.add(
        ParsedLedgerDraft(
          id: _buildId(timestamp, 0),
          type: LedgerEntryType.expense,
          amount: 0,
          note: cleaned,
          rawTranscript: cleaned,
          language: language,
          confidence: 0.25,
          timestamp: timestamp,
        ),
      );
    }

    return results;
  }

  ParsedLedgerDraft? _parseClause(
    String clause, {
    required int index,
    required String rawTranscript,
    required String language,
    required DateTime timestamp,
  }) {
    final lower = clause.toLowerCase();
    final amount = _extractAmount(clause);
    final classification = _classifyClause(lower);
    final person = classification.type == LedgerEntryType.udhaarGiven ||
            classification.type == LedgerEntryType.udhaarReceived
        ? _extractPerson(clause)
        : null;

    var confidence = classification.baseConfidence;
    if (amount == null || amount <= 0) {
      confidence = min(confidence, 0.35);
    } else if (classification.matchedKeyword) {
      confidence = max(confidence, 0.85);
    }
    if ((classification.type == LedgerEntryType.udhaarGiven ||
            classification.type == LedgerEntryType.udhaarReceived) &&
        person == null) {
      confidence = min(confidence, 0.55);
    }

    return ParsedLedgerDraft(
      id: _buildId(timestamp, index),
      type: classification.type,
      amount: amount ?? 0,
      personName: person,
      note: clause,
      rawTranscript: rawTranscript,
      language: language,
      confidence: double.parse(confidence.toStringAsFixed(2)),
      timestamp: timestamp,
    );
  }

  double? _extractAmount(String clause) {
    final digitMatch = _digitAmountRegex.firstMatch(clause);
    if (digitMatch != null) {
      final numeric = digitMatch.group(1)?.replaceAll(',', '');
      final parsed = numeric != null ? double.tryParse(numeric) : null;
      if (parsed != null) return parsed;
    }

    final lower = clause.toLowerCase();
    if (lower.contains('dedh sau') || lower.contains('didh shambhar')) {
      return 150;
    }
    if (lower.contains('dhai sau') || lower.contains('adich')) {
      return 250;
    }

    final tokens = lower
        .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    var total = 0;
    var current = 0;
    var foundWord = false;

    for (final token in tokens) {
      if (_numberWords.containsKey(token)) {
        current += _numberWords[token]!;
        foundWord = true;
      } else if (_multipliers.containsKey(token)) {
        final mult = _multipliers[token]!;
        current = (current == 0 ? 1 : current) * mult;
        if (mult >= 1000) {
          total += current;
          current = 0;
        }
        foundWord = true;
      }
    }

    final sum = total + current;
    return foundWord && sum > 0 ? sum.toDouble() : null;
  }

  _Classification _classifyClause(String lower) {
    const udhaarKeywords = [
      'udhaar',
      'udhar',
      'udhari',
      'baaki',
      'baki',
      'saala',
      'sala',
      'loan',
      'credit',
      'उधार',
      'बाकी',
      'ಸಾಲ',
      'ಬಾಕಿ',
    ];
    const returnedKeywords = [
      'wapas',
      'wapis',
      'vapasi',
      'returned',
      'received',
      'mila',
      'jama',
      'settled',
      'parat',
      'chuka',
      'वापस',
      'मिळाले',
      'ಪಾವತಿ',
      'ಹಿಂತಿರುಗಿ',
    ];
    const fuelKeywords = [
      'fuel',
      'petrol',
      'diesel',
      'cng',
      'gas',
      'pump',
      'indhan',
      'tel',
      'इंधन',
      'पेट्रोल',
      'डिझेल',
      'ಇಂಧನ',
      'ಪೆಟ್ರೋಲ್',
      'ಡೀಸೆಲ್',
    ];
    const incomeKeywords = [
      'income',
      'earn',
      'earning',
      'trip',
      'bhada',
      'kamai',
      'fare',
      'sawari',
      'bhatta',
      'collection',
      'कमाई',
      'भाडे',
      'ಗಳಿಕೆ',
      'ಬಾಡಿಗೆ',
    ];
    const expenseKeywords = [
      'repair',
      'puncture',
      'tyre',
      'tire',
      'oil',
      'service',
      'garage',
      'toll',
      'tea',
      'chai',
      'nashta',
      'khana',
      'parking',
      'fine',
      'expense',
      'kharcha',
      'खर्च',
      'दुरुस्ती',
      'ಖರ್ಚು',
      'ರಿಪೇರಿ',
    ];

    final hasUdhaar = udhaarKeywords.any(lower.contains);
    final hasReturned = returnedKeywords.any(lower.contains);

    if (hasUdhaar && hasReturned) {
      return const _Classification(LedgerEntryType.udhaarReceived, 0.90, true);
    }
    if (hasUdhaar) {
      return const _Classification(LedgerEntryType.udhaarGiven, 0.90, true);
    }
    if (hasReturned && !fuelKeywords.any(lower.contains)) {
      return const _Classification(LedgerEntryType.udhaarReceived, 0.85, true);
    }
    if (fuelKeywords.any(lower.contains)) {
      return const _Classification(LedgerEntryType.fuel, 0.92, true);
    }
    if (incomeKeywords.any(lower.contains)) {
      return const _Classification(LedgerEntryType.income, 0.90, true);
    }
    if (expenseKeywords.any(lower.contains)) {
      return const _Classification(LedgerEntryType.expense, 0.88, true);
    }
    return const _Classification(LedgerEntryType.expense, 0.45, false);
  }

  String? _extractPerson(String clause) {
    // Pattern 1: "<Name> ne/la/ge ..."
    final postposition = RegExp(
      r'\b([A-Za-z\u0900-\u097F\u0C80-\u0CFF]{2,24})\s+(?:ne|la|ge|ko|ने|ला|ಗೆ)\b',
      caseSensitive: false,
    ).firstMatch(clause);
    if (postposition != null) {
      final candidate = postposition.group(1)!;
      if (!_stopWords.contains(candidate.toLowerCase())) {
        return _titleCase(candidate);
      }
    }

    // Pattern 2: "to/from <Name>"
    final preposition = RegExp(
      r'\b(?:to|from)\s+([A-Za-z]{2,24})\b',
      caseSensitive: false,
    ).firstMatch(clause);
    if (preposition != null) {
      final candidate = preposition.group(1)!;
      if (!_stopWords.contains(candidate.toLowerCase())) {
        return _titleCase(candidate);
      }
    }

    // Pattern 3: First non-stopword capitalized/alphabetic token
    final words = clause
        .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2)
        .toList();
    for (final w in words) {
      final lower = w.toLowerCase();
      if (_stopWords.contains(lower) ||
          _numberWords.containsKey(lower) ||
          _multipliers.containsKey(lower)) {
        continue;
      }
      if (RegExp(r'^[A-Z]').hasMatch(w) ||
          RegExp(r'[\u0900-\u097F\u0C80-\u0CFF]').hasMatch(w)) {
        return _titleCase(w);
      }
    }
    return null;
  }

  String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  String _buildId(DateTime ts, int index) {
    return 'vk_${ts.microsecondsSinceEpoch}_$index';
  }
}

class _Classification {
  const _Classification(this.type, this.baseConfidence, this.matchedKeyword);

  final LedgerEntryType type;
  final double baseConfidence;
  final bool matchedKeyword;
}
