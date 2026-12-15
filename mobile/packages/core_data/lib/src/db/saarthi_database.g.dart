// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saarthi_database.dart';

// ignore_for_file: type=lint
class $LedgerEntriesTable extends LedgerEntries
    with TableInfo<$LedgerEntriesTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryTypeMeta = const VerificationMeta(
    'entryType',
  );
  @override
  late final GeneratedColumn<String> entryType = GeneratedColumn<String>(
    'entry_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personNameMeta = const VerificationMeta(
    'personName',
  );
  @override
  late final GeneratedColumn<String> personName = GeneratedColumn<String>(
    'person_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rawTranscriptMeta = const VerificationMeta(
    'rawTranscript',
  );
  @override
  late final GeneratedColumn<String> rawTranscript = GeneratedColumn<String>(
    'raw_transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('hi'),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryType,
    amount,
    personName,
    note,
    rawTranscript,
    language,
    confidence,
    createdAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_type')) {
      context.handle(
        _entryTypeMeta,
        entryType.isAcceptableOrUnknown(data['entry_type']!, _entryTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entryTypeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('person_name')) {
      context.handle(
        _personNameMeta,
        personName.isAcceptableOrUnknown(data['person_name']!, _personNameMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('raw_transcript')) {
      context.handle(
        _rawTranscriptMeta,
        rawTranscript.isAcceptableOrUnknown(
          data['raw_transcript']!,
          _rawTranscriptMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      personName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_name'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      rawTranscript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_transcript'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final String id;
  final String entryType;
  final double amount;
  final String? personName;
  final String note;
  final String rawTranscript;
  final String language;
  final double confidence;
  final DateTime createdAt;
  final bool synced;
  const LedgerEntry({
    required this.id,
    required this.entryType,
    required this.amount,
    this.personName,
    required this.note,
    required this.rawTranscript,
    required this.language,
    required this.confidence,
    required this.createdAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_type'] = Variable<String>(entryType);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || personName != null) {
      map['person_name'] = Variable<String>(personName);
    }
    map['note'] = Variable<String>(note);
    map['raw_transcript'] = Variable<String>(rawTranscript);
    map['language'] = Variable<String>(language);
    map['confidence'] = Variable<double>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      id: Value(id),
      entryType: Value(entryType),
      amount: Value(amount),
      personName: personName == null && nullToAbsent
          ? const Value.absent()
          : Value(personName),
      note: Value(note),
      rawTranscript: Value(rawTranscript),
      language: Value(language),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      id: serializer.fromJson<String>(json['id']),
      entryType: serializer.fromJson<String>(json['entryType']),
      amount: serializer.fromJson<double>(json['amount']),
      personName: serializer.fromJson<String?>(json['personName']),
      note: serializer.fromJson<String>(json['note']),
      rawTranscript: serializer.fromJson<String>(json['rawTranscript']),
      language: serializer.fromJson<String>(json['language']),
      confidence: serializer.fromJson<double>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entryType': serializer.toJson<String>(entryType),
      'amount': serializer.toJson<double>(amount),
      'personName': serializer.toJson<String?>(personName),
      'note': serializer.toJson<String>(note),
      'rawTranscript': serializer.toJson<String>(rawTranscript),
      'language': serializer.toJson<String>(language),
      'confidence': serializer.toJson<double>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  LedgerEntry copyWith({
    String? id,
    String? entryType,
    double? amount,
    Value<String?> personName = const Value.absent(),
    String? note,
    String? rawTranscript,
    String? language,
    double? confidence,
    DateTime? createdAt,
    bool? synced,
  }) => LedgerEntry(
    id: id ?? this.id,
    entryType: entryType ?? this.entryType,
    amount: amount ?? this.amount,
    personName: personName.present ? personName.value : this.personName,
    note: note ?? this.note,
    rawTranscript: rawTranscript ?? this.rawTranscript,
    language: language ?? this.language,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      entryType: data.entryType.present ? data.entryType.value : this.entryType,
      amount: data.amount.present ? data.amount.value : this.amount,
      personName: data.personName.present
          ? data.personName.value
          : this.personName,
      note: data.note.present ? data.note.value : this.note,
      rawTranscript: data.rawTranscript.present
          ? data.rawTranscript.value
          : this.rawTranscript,
      language: data.language.present ? data.language.value : this.language,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('id: $id, ')
          ..write('entryType: $entryType, ')
          ..write('amount: $amount, ')
          ..write('personName: $personName, ')
          ..write('note: $note, ')
          ..write('rawTranscript: $rawTranscript, ')
          ..write('language: $language, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryType,
    amount,
    personName,
    note,
    rawTranscript,
    language,
    confidence,
    createdAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.id == this.id &&
          other.entryType == this.entryType &&
          other.amount == this.amount &&
          other.personName == this.personName &&
          other.note == this.note &&
          other.rawTranscript == this.rawTranscript &&
          other.language == this.language &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<String> id;
  final Value<String> entryType;
  final Value<double> amount;
  final Value<String?> personName;
  final Value<String> note;
  final Value<String> rawTranscript;
  final Value<String> language;
  final Value<double> confidence;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const LedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.entryType = const Value.absent(),
    this.amount = const Value.absent(),
    this.personName = const Value.absent(),
    this.note = const Value.absent(),
    this.rawTranscript = const Value.absent(),
    this.language = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    required String id,
    required String entryType,
    required double amount,
    this.personName = const Value.absent(),
    this.note = const Value.absent(),
    this.rawTranscript = const Value.absent(),
    this.language = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryType = Value(entryType),
       amount = Value(amount);
  static Insertable<LedgerEntry> custom({
    Expression<String>? id,
    Expression<String>? entryType,
    Expression<double>? amount,
    Expression<String>? personName,
    Expression<String>? note,
    Expression<String>? rawTranscript,
    Expression<String>? language,
    Expression<double>? confidence,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryType != null) 'entry_type': entryType,
      if (amount != null) 'amount': amount,
      if (personName != null) 'person_name': personName,
      if (note != null) 'note': note,
      if (rawTranscript != null) 'raw_transcript': rawTranscript,
      if (language != null) 'language': language,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? entryType,
    Value<double>? amount,
    Value<String?>? personName,
    Value<String>? note,
    Value<String>? rawTranscript,
    Value<String>? language,
    Value<double>? confidence,
    Value<DateTime>? createdAt,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return LedgerEntriesCompanion(
      id: id ?? this.id,
      entryType: entryType ?? this.entryType,
      amount: amount ?? this.amount,
      personName: personName ?? this.personName,
      note: note ?? this.note,
      rawTranscript: rawTranscript ?? this.rawTranscript,
      language: language ?? this.language,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryType.present) {
      map['entry_type'] = Variable<String>(entryType.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (personName.present) {
      map['person_name'] = Variable<String>(personName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rawTranscript.present) {
      map['raw_transcript'] = Variable<String>(rawTranscript.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('entryType: $entryType, ')
          ..write('amount: $amount, ')
          ..write('personName: $personName, ')
          ..write('note: $note, ')
          ..write('rawTranscript: $rawTranscript, ')
          ..write('language: $language, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DuesRecordsTable extends DuesRecords
    with TableInfo<$DuesRecordsTable, DuesRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuesRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personNameMeta = const VerificationMeta(
    'personName',
  );
  @override
  late final GeneratedColumn<String> personName = GeneratedColumn<String>(
    'person_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netBalanceMeta = const VerificationMeta(
    'netBalance',
  );
  @override
  late final GeneratedColumn<double> netBalance = GeneratedColumn<double>(
    'net_balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [personName, netBalance, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dues_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuesRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_name')) {
      context.handle(
        _personNameMeta,
        personName.isAcceptableOrUnknown(data['person_name']!, _personNameMeta),
      );
    } else if (isInserting) {
      context.missing(_personNameMeta);
    }
    if (data.containsKey('net_balance')) {
      context.handle(
        _netBalanceMeta,
        netBalance.isAcceptableOrUnknown(data['net_balance']!, _netBalanceMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personName};
  @override
  DuesRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuesRecord(
      personName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_name'],
      )!,
      netBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}net_balance'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DuesRecordsTable createAlias(String alias) {
    return $DuesRecordsTable(attachedDatabase, alias);
  }
}

class DuesRecord extends DataClass implements Insertable<DuesRecord> {
  final String personName;
  final double netBalance;
  final DateTime updatedAt;
  const DuesRecord({
    required this.personName,
    required this.netBalance,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_name'] = Variable<String>(personName);
    map['net_balance'] = Variable<double>(netBalance);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DuesRecordsCompanion toCompanion(bool nullToAbsent) {
    return DuesRecordsCompanion(
      personName: Value(personName),
      netBalance: Value(netBalance),
      updatedAt: Value(updatedAt),
    );
  }

  factory DuesRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuesRecord(
      personName: serializer.fromJson<String>(json['personName']),
      netBalance: serializer.fromJson<double>(json['netBalance']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personName': serializer.toJson<String>(personName),
      'netBalance': serializer.toJson<double>(netBalance),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DuesRecord copyWith({
    String? personName,
    double? netBalance,
    DateTime? updatedAt,
  }) => DuesRecord(
    personName: personName ?? this.personName,
    netBalance: netBalance ?? this.netBalance,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DuesRecord copyWithCompanion(DuesRecordsCompanion data) {
    return DuesRecord(
      personName: data.personName.present
          ? data.personName.value
          : this.personName,
      netBalance: data.netBalance.present
          ? data.netBalance.value
          : this.netBalance,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuesRecord(')
          ..write('personName: $personName, ')
          ..write('netBalance: $netBalance, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(personName, netBalance, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuesRecord &&
          other.personName == this.personName &&
          other.netBalance == this.netBalance &&
          other.updatedAt == this.updatedAt);
}

class DuesRecordsCompanion extends UpdateCompanion<DuesRecord> {
  final Value<String> personName;
  final Value<double> netBalance;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DuesRecordsCompanion({
    this.personName = const Value.absent(),
    this.netBalance = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DuesRecordsCompanion.insert({
    required String personName,
    this.netBalance = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : personName = Value(personName);
  static Insertable<DuesRecord> custom({
    Expression<String>? personName,
    Expression<double>? netBalance,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personName != null) 'person_name': personName,
      if (netBalance != null) 'net_balance': netBalance,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DuesRecordsCompanion copyWith({
    Value<String>? personName,
    Value<double>? netBalance,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DuesRecordsCompanion(
      personName: personName ?? this.personName,
      netBalance: netBalance ?? this.netBalance,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personName.present) {
      map['person_name'] = Variable<String>(personName.value);
    }
    if (netBalance.present) {
      map['net_balance'] = Variable<double>(netBalance.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuesRecordsCompanion(')
          ..write('personName: $personName, ')
          ..write('netBalance: $netBalance, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthEventsTable extends HealthEvents
    with TableInfo<$HealthEventsTable, HealthEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faultLabelMeta = const VerificationMeta(
    'faultLabel',
  );
  @override
  late final GeneratedColumn<String> faultLabel = GeneratedColumn<String>(
    'fault_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urgencyMeta = const VerificationMeta(
    'urgency',
  );
  @override
  late final GeneratedColumn<String> urgency = GeneratedColumn<String>(
    'urgency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adviceMeta = const VerificationMeta('advice');
  @override
  late final GeneratedColumn<String> advice = GeneratedColumn<String>(
    'advice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latencyMsMeta = const VerificationMeta(
    'latencyMs',
  );
  @override
  late final GeneratedColumn<double> latencyMs = GeneratedColumn<double>(
    'latency_ms',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    faultLabel,
    confidence,
    urgency,
    advice,
    latencyMs,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('fault_label')) {
      context.handle(
        _faultLabelMeta,
        faultLabel.isAcceptableOrUnknown(data['fault_label']!, _faultLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_faultLabelMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('urgency')) {
      context.handle(
        _urgencyMeta,
        urgency.isAcceptableOrUnknown(data['urgency']!, _urgencyMeta),
      );
    } else if (isInserting) {
      context.missing(_urgencyMeta);
    }
    if (data.containsKey('advice')) {
      context.handle(
        _adviceMeta,
        advice.isAcceptableOrUnknown(data['advice']!, _adviceMeta),
      );
    } else if (isInserting) {
      context.missing(_adviceMeta);
    }
    if (data.containsKey('latency_ms')) {
      context.handle(
        _latencyMsMeta,
        latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      faultLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fault_label'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      urgency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urgency'],
      )!,
      advice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}advice'],
      )!,
      latencyMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latency_ms'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HealthEventsTable createAlias(String alias) {
    return $HealthEventsTable(attachedDatabase, alias);
  }
}

class HealthEvent extends DataClass implements Insertable<HealthEvent> {
  final String id;
  final String faultLabel;
  final double confidence;
  final String urgency;
  final String advice;
  final double latencyMs;
  final DateTime createdAt;
  const HealthEvent({
    required this.id,
    required this.faultLabel,
    required this.confidence,
    required this.urgency,
    required this.advice,
    required this.latencyMs,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['fault_label'] = Variable<String>(faultLabel);
    map['confidence'] = Variable<double>(confidence);
    map['urgency'] = Variable<String>(urgency);
    map['advice'] = Variable<String>(advice);
    map['latency_ms'] = Variable<double>(latencyMs);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HealthEventsCompanion toCompanion(bool nullToAbsent) {
    return HealthEventsCompanion(
      id: Value(id),
      faultLabel: Value(faultLabel),
      confidence: Value(confidence),
      urgency: Value(urgency),
      advice: Value(advice),
      latencyMs: Value(latencyMs),
      createdAt: Value(createdAt),
    );
  }

  factory HealthEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthEvent(
      id: serializer.fromJson<String>(json['id']),
      faultLabel: serializer.fromJson<String>(json['faultLabel']),
      confidence: serializer.fromJson<double>(json['confidence']),
      urgency: serializer.fromJson<String>(json['urgency']),
      advice: serializer.fromJson<String>(json['advice']),
      latencyMs: serializer.fromJson<double>(json['latencyMs']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'faultLabel': serializer.toJson<String>(faultLabel),
      'confidence': serializer.toJson<double>(confidence),
      'urgency': serializer.toJson<String>(urgency),
      'advice': serializer.toJson<String>(advice),
      'latencyMs': serializer.toJson<double>(latencyMs),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HealthEvent copyWith({
    String? id,
    String? faultLabel,
    double? confidence,
    String? urgency,
    String? advice,
    double? latencyMs,
    DateTime? createdAt,
  }) => HealthEvent(
    id: id ?? this.id,
    faultLabel: faultLabel ?? this.faultLabel,
    confidence: confidence ?? this.confidence,
    urgency: urgency ?? this.urgency,
    advice: advice ?? this.advice,
    latencyMs: latencyMs ?? this.latencyMs,
    createdAt: createdAt ?? this.createdAt,
  );
  HealthEvent copyWithCompanion(HealthEventsCompanion data) {
    return HealthEvent(
      id: data.id.present ? data.id.value : this.id,
      faultLabel: data.faultLabel.present
          ? data.faultLabel.value
          : this.faultLabel,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      urgency: data.urgency.present ? data.urgency.value : this.urgency,
      advice: data.advice.present ? data.advice.value : this.advice,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthEvent(')
          ..write('id: $id, ')
          ..write('faultLabel: $faultLabel, ')
          ..write('confidence: $confidence, ')
          ..write('urgency: $urgency, ')
          ..write('advice: $advice, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    faultLabel,
    confidence,
    urgency,
    advice,
    latencyMs,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthEvent &&
          other.id == this.id &&
          other.faultLabel == this.faultLabel &&
          other.confidence == this.confidence &&
          other.urgency == this.urgency &&
          other.advice == this.advice &&
          other.latencyMs == this.latencyMs &&
          other.createdAt == this.createdAt);
}

class HealthEventsCompanion extends UpdateCompanion<HealthEvent> {
  final Value<String> id;
  final Value<String> faultLabel;
  final Value<double> confidence;
  final Value<String> urgency;
  final Value<String> advice;
  final Value<double> latencyMs;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HealthEventsCompanion({
    this.id = const Value.absent(),
    this.faultLabel = const Value.absent(),
    this.confidence = const Value.absent(),
    this.urgency = const Value.absent(),
    this.advice = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthEventsCompanion.insert({
    required String id,
    required String faultLabel,
    required double confidence,
    required String urgency,
    required String advice,
    this.latencyMs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       faultLabel = Value(faultLabel),
       confidence = Value(confidence),
       urgency = Value(urgency),
       advice = Value(advice);
  static Insertable<HealthEvent> custom({
    Expression<String>? id,
    Expression<String>? faultLabel,
    Expression<double>? confidence,
    Expression<String>? urgency,
    Expression<String>? advice,
    Expression<double>? latencyMs,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (faultLabel != null) 'fault_label': faultLabel,
      if (confidence != null) 'confidence': confidence,
      if (urgency != null) 'urgency': urgency,
      if (advice != null) 'advice': advice,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? faultLabel,
    Value<double>? confidence,
    Value<String>? urgency,
    Value<String>? advice,
    Value<double>? latencyMs,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HealthEventsCompanion(
      id: id ?? this.id,
      faultLabel: faultLabel ?? this.faultLabel,
      confidence: confidence ?? this.confidence,
      urgency: urgency ?? this.urgency,
      advice: advice ?? this.advice,
      latencyMs: latencyMs ?? this.latencyMs,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (faultLabel.present) {
      map['fault_label'] = Variable<String>(faultLabel.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (urgency.present) {
      map['urgency'] = Variable<String>(urgency.value);
    }
    if (advice.present) {
      map['advice'] = Variable<String>(advice.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<double>(latencyMs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthEventsCompanion(')
          ..write('id: $id, ')
          ..write('faultLabel: $faultLabel, ')
          ..write('confidence: $confidence, ')
          ..write('urgency: $urgency, ')
          ..write('advice: $advice, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EngineBaselinesTable extends EngineBaselines
    with TableInfo<$EngineBaselinesTable, EngineBaseline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EngineBaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingJsonMeta = const VerificationMeta(
    'embeddingJson',
  );
  @override
  late final GeneratedColumn<String> embeddingJson = GeneratedColumn<String>(
    'embedding_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  @override
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(16000),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    embeddingJson,
    sampleRate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'engine_baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<EngineBaseline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('embedding_json')) {
      context.handle(
        _embeddingJsonMeta,
        embeddingJson.isAcceptableOrUnknown(
          data['embedding_json']!,
          _embeddingJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_embeddingJsonMeta);
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EngineBaseline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EngineBaseline(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      embeddingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding_json'],
      )!,
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EngineBaselinesTable createAlias(String alias) {
    return $EngineBaselinesTable(attachedDatabase, alias);
  }
}

class EngineBaseline extends DataClass implements Insertable<EngineBaseline> {
  final String id;
  final String label;
  final String embeddingJson;
  final int sampleRate;
  final DateTime createdAt;
  const EngineBaseline({
    required this.id,
    required this.label,
    required this.embeddingJson,
    required this.sampleRate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['embedding_json'] = Variable<String>(embeddingJson);
    map['sample_rate'] = Variable<int>(sampleRate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EngineBaselinesCompanion toCompanion(bool nullToAbsent) {
    return EngineBaselinesCompanion(
      id: Value(id),
      label: Value(label),
      embeddingJson: Value(embeddingJson),
      sampleRate: Value(sampleRate),
      createdAt: Value(createdAt),
    );
  }

  factory EngineBaseline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EngineBaseline(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      embeddingJson: serializer.fromJson<String>(json['embeddingJson']),
      sampleRate: serializer.fromJson<int>(json['sampleRate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'embeddingJson': serializer.toJson<String>(embeddingJson),
      'sampleRate': serializer.toJson<int>(sampleRate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EngineBaseline copyWith({
    String? id,
    String? label,
    String? embeddingJson,
    int? sampleRate,
    DateTime? createdAt,
  }) => EngineBaseline(
    id: id ?? this.id,
    label: label ?? this.label,
    embeddingJson: embeddingJson ?? this.embeddingJson,
    sampleRate: sampleRate ?? this.sampleRate,
    createdAt: createdAt ?? this.createdAt,
  );
  EngineBaseline copyWithCompanion(EngineBaselinesCompanion data) {
    return EngineBaseline(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      embeddingJson: data.embeddingJson.present
          ? data.embeddingJson.value
          : this.embeddingJson,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EngineBaseline(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('embeddingJson: $embeddingJson, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, label, embeddingJson, sampleRate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EngineBaseline &&
          other.id == this.id &&
          other.label == this.label &&
          other.embeddingJson == this.embeddingJson &&
          other.sampleRate == this.sampleRate &&
          other.createdAt == this.createdAt);
}

class EngineBaselinesCompanion extends UpdateCompanion<EngineBaseline> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> embeddingJson;
  final Value<int> sampleRate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EngineBaselinesCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.embeddingJson = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EngineBaselinesCompanion.insert({
    required String id,
    required String label,
    required String embeddingJson,
    this.sampleRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       embeddingJson = Value(embeddingJson);
  static Insertable<EngineBaseline> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? embeddingJson,
    Expression<int>? sampleRate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (embeddingJson != null) 'embedding_json': embeddingJson,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EngineBaselinesCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? embeddingJson,
    Value<int>? sampleRate,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EngineBaselinesCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      embeddingJson: embeddingJson ?? this.embeddingJson,
      sampleRate: sampleRate ?? this.sampleRate,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (embeddingJson.present) {
      map['embedding_json'] = Variable<String>(embeddingJson.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EngineBaselinesCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('embeddingJson: $embeddingJson, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoadEventsTable extends RoadEvents
    with TableInfo<$RoadEventsTable, RoadEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoadEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latRoundedMeta = const VerificationMeta(
    'latRounded',
  );
  @override
  late final GeneratedColumn<double> latRounded = GeneratedColumn<double>(
    'lat_rounded',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngRoundedMeta = const VerificationMeta(
    'lngRounded',
  );
  @override
  late final GeneratedColumn<double> lngRounded = GeneratedColumn<double>(
    'lng_rounded',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segmentKeyMeta = const VerificationMeta(
    'segmentKey',
  );
  @override
  late final GeneratedColumn<String> segmentKey = GeneratedColumn<String>(
    'segment_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<double> severity = GeneratedColumn<double>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('imu'),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    latRounded,
    lngRounded,
    segmentKey,
    eventType,
    severity,
    speedKmh,
    source,
    recordedAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'road_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoadEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lat_rounded')) {
      context.handle(
        _latRoundedMeta,
        latRounded.isAcceptableOrUnknown(data['lat_rounded']!, _latRoundedMeta),
      );
    } else if (isInserting) {
      context.missing(_latRoundedMeta);
    }
    if (data.containsKey('lng_rounded')) {
      context.handle(
        _lngRoundedMeta,
        lngRounded.isAcceptableOrUnknown(data['lng_rounded']!, _lngRoundedMeta),
      );
    } else if (isInserting) {
      context.missing(_lngRoundedMeta);
    }
    if (data.containsKey('segment_key')) {
      context.handle(
        _segmentKeyMeta,
        segmentKey.isAcceptableOrUnknown(data['segment_key']!, _segmentKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentKeyMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    } else if (isInserting) {
      context.missing(_severityMeta);
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoadEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoadEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      latRounded: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat_rounded'],
      )!,
      lngRounded: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng_rounded'],
      )!,
      segmentKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_key'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}severity'],
      )!,
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $RoadEventsTable createAlias(String alias) {
    return $RoadEventsTable(attachedDatabase, alias);
  }
}

class RoadEvent extends DataClass implements Insertable<RoadEvent> {
  final String id;
  final double latRounded;
  final double lngRounded;
  final String segmentKey;
  final String eventType;
  final double severity;
  final double speedKmh;
  final String source;
  final DateTime recordedAt;
  final bool synced;
  const RoadEvent({
    required this.id,
    required this.latRounded,
    required this.lngRounded,
    required this.segmentKey,
    required this.eventType,
    required this.severity,
    required this.speedKmh,
    required this.source,
    required this.recordedAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lat_rounded'] = Variable<double>(latRounded);
    map['lng_rounded'] = Variable<double>(lngRounded);
    map['segment_key'] = Variable<String>(segmentKey);
    map['event_type'] = Variable<String>(eventType);
    map['severity'] = Variable<double>(severity);
    map['speed_kmh'] = Variable<double>(speedKmh);
    map['source'] = Variable<String>(source);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  RoadEventsCompanion toCompanion(bool nullToAbsent) {
    return RoadEventsCompanion(
      id: Value(id),
      latRounded: Value(latRounded),
      lngRounded: Value(lngRounded),
      segmentKey: Value(segmentKey),
      eventType: Value(eventType),
      severity: Value(severity),
      speedKmh: Value(speedKmh),
      source: Value(source),
      recordedAt: Value(recordedAt),
      synced: Value(synced),
    );
  }

  factory RoadEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoadEvent(
      id: serializer.fromJson<String>(json['id']),
      latRounded: serializer.fromJson<double>(json['latRounded']),
      lngRounded: serializer.fromJson<double>(json['lngRounded']),
      segmentKey: serializer.fromJson<String>(json['segmentKey']),
      eventType: serializer.fromJson<String>(json['eventType']),
      severity: serializer.fromJson<double>(json['severity']),
      speedKmh: serializer.fromJson<double>(json['speedKmh']),
      source: serializer.fromJson<String>(json['source']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'latRounded': serializer.toJson<double>(latRounded),
      'lngRounded': serializer.toJson<double>(lngRounded),
      'segmentKey': serializer.toJson<String>(segmentKey),
      'eventType': serializer.toJson<String>(eventType),
      'severity': serializer.toJson<double>(severity),
      'speedKmh': serializer.toJson<double>(speedKmh),
      'source': serializer.toJson<String>(source),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  RoadEvent copyWith({
    String? id,
    double? latRounded,
    double? lngRounded,
    String? segmentKey,
    String? eventType,
    double? severity,
    double? speedKmh,
    String? source,
    DateTime? recordedAt,
    bool? synced,
  }) => RoadEvent(
    id: id ?? this.id,
    latRounded: latRounded ?? this.latRounded,
    lngRounded: lngRounded ?? this.lngRounded,
    segmentKey: segmentKey ?? this.segmentKey,
    eventType: eventType ?? this.eventType,
    severity: severity ?? this.severity,
    speedKmh: speedKmh ?? this.speedKmh,
    source: source ?? this.source,
    recordedAt: recordedAt ?? this.recordedAt,
    synced: synced ?? this.synced,
  );
  RoadEvent copyWithCompanion(RoadEventsCompanion data) {
    return RoadEvent(
      id: data.id.present ? data.id.value : this.id,
      latRounded: data.latRounded.present
          ? data.latRounded.value
          : this.latRounded,
      lngRounded: data.lngRounded.present
          ? data.lngRounded.value
          : this.lngRounded,
      segmentKey: data.segmentKey.present
          ? data.segmentKey.value
          : this.segmentKey,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      severity: data.severity.present ? data.severity.value : this.severity,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      source: data.source.present ? data.source.value : this.source,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoadEvent(')
          ..write('id: $id, ')
          ..write('latRounded: $latRounded, ')
          ..write('lngRounded: $lngRounded, ')
          ..write('segmentKey: $segmentKey, ')
          ..write('eventType: $eventType, ')
          ..write('severity: $severity, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('source: $source, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    latRounded,
    lngRounded,
    segmentKey,
    eventType,
    severity,
    speedKmh,
    source,
    recordedAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoadEvent &&
          other.id == this.id &&
          other.latRounded == this.latRounded &&
          other.lngRounded == this.lngRounded &&
          other.segmentKey == this.segmentKey &&
          other.eventType == this.eventType &&
          other.severity == this.severity &&
          other.speedKmh == this.speedKmh &&
          other.source == this.source &&
          other.recordedAt == this.recordedAt &&
          other.synced == this.synced);
}

class RoadEventsCompanion extends UpdateCompanion<RoadEvent> {
  final Value<String> id;
  final Value<double> latRounded;
  final Value<double> lngRounded;
  final Value<String> segmentKey;
  final Value<String> eventType;
  final Value<double> severity;
  final Value<double> speedKmh;
  final Value<String> source;
  final Value<DateTime> recordedAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const RoadEventsCompanion({
    this.id = const Value.absent(),
    this.latRounded = const Value.absent(),
    this.lngRounded = const Value.absent(),
    this.segmentKey = const Value.absent(),
    this.eventType = const Value.absent(),
    this.severity = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.source = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoadEventsCompanion.insert({
    required String id,
    required double latRounded,
    required double lngRounded,
    required String segmentKey,
    required String eventType,
    required double severity,
    this.speedKmh = const Value.absent(),
    this.source = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       latRounded = Value(latRounded),
       lngRounded = Value(lngRounded),
       segmentKey = Value(segmentKey),
       eventType = Value(eventType),
       severity = Value(severity);
  static Insertable<RoadEvent> custom({
    Expression<String>? id,
    Expression<double>? latRounded,
    Expression<double>? lngRounded,
    Expression<String>? segmentKey,
    Expression<String>? eventType,
    Expression<double>? severity,
    Expression<double>? speedKmh,
    Expression<String>? source,
    Expression<DateTime>? recordedAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (latRounded != null) 'lat_rounded': latRounded,
      if (lngRounded != null) 'lng_rounded': lngRounded,
      if (segmentKey != null) 'segment_key': segmentKey,
      if (eventType != null) 'event_type': eventType,
      if (severity != null) 'severity': severity,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (source != null) 'source': source,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoadEventsCompanion copyWith({
    Value<String>? id,
    Value<double>? latRounded,
    Value<double>? lngRounded,
    Value<String>? segmentKey,
    Value<String>? eventType,
    Value<double>? severity,
    Value<double>? speedKmh,
    Value<String>? source,
    Value<DateTime>? recordedAt,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return RoadEventsCompanion(
      id: id ?? this.id,
      latRounded: latRounded ?? this.latRounded,
      lngRounded: lngRounded ?? this.lngRounded,
      segmentKey: segmentKey ?? this.segmentKey,
      eventType: eventType ?? this.eventType,
      severity: severity ?? this.severity,
      speedKmh: speedKmh ?? this.speedKmh,
      source: source ?? this.source,
      recordedAt: recordedAt ?? this.recordedAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (latRounded.present) {
      map['lat_rounded'] = Variable<double>(latRounded.value);
    }
    if (lngRounded.present) {
      map['lng_rounded'] = Variable<double>(lngRounded.value);
    }
    if (segmentKey.present) {
      map['segment_key'] = Variable<String>(segmentKey.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (severity.present) {
      map['severity'] = Variable<double>(severity.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoadEventsCompanion(')
          ..write('id: $id, ')
          ..write('latRounded: $latRounded, ')
          ..write('lngRounded: $lngRounded, ')
          ..write('segmentKey: $segmentKey, ')
          ..write('eventType: $eventType, ')
          ..write('severity: $severity, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('source: $source, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerfMetricsTable extends PerfMetrics
    with TableInfo<$PerfMetricsTable, PerfMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    name,
    value,
    unit,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perf_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerfMetric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfMetric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $PerfMetricsTable createAlias(String alias) {
    return $PerfMetricsTable(attachedDatabase, alias);
  }
}

class PerfMetric extends DataClass implements Insertable<PerfMetric> {
  final int id;
  final String category;
  final String name;
  final double value;
  final String unit;
  final DateTime recordedAt;
  const PerfMetric({
    required this.id,
    required this.category,
    required this.name,
    required this.value,
    required this.unit,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  PerfMetricsCompanion toCompanion(bool nullToAbsent) {
    return PerfMetricsCompanion(
      id: Value(id),
      category: Value(category),
      name: Value(name),
      value: Value(value),
      unit: Value(unit),
      recordedAt: Value(recordedAt),
    );
  }

  factory PerfMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfMetric(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  PerfMetric copyWith({
    int? id,
    String? category,
    String? name,
    double? value,
    String? unit,
    DateTime? recordedAt,
  }) => PerfMetric(
    id: id ?? this.id,
    category: category ?? this.category,
    name: name ?? this.name,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  PerfMetric copyWithCompanion(PerfMetricsCompanion data) {
    return PerfMetric(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfMetric(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, name, value, unit, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfMetric &&
          other.id == this.id &&
          other.category == this.category &&
          other.name == this.name &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.recordedAt == this.recordedAt);
}

class PerfMetricsCompanion extends UpdateCompanion<PerfMetric> {
  final Value<int> id;
  final Value<String> category;
  final Value<String> name;
  final Value<double> value;
  final Value<String> unit;
  final Value<DateTime> recordedAt;
  const PerfMetricsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  PerfMetricsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String name,
    required double value,
    required String unit,
    this.recordedAt = const Value.absent(),
  }) : category = Value(category),
       name = Value(name),
       value = Value(value),
       unit = Value(unit);
  static Insertable<PerfMetric> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? name,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  PerfMetricsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String>? name,
    Value<double>? value,
    Value<String>? unit,
    Value<DateTime>? recordedAt,
  }) {
    return PerfMetricsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfMetricsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$SaarthiDatabase extends GeneratedDatabase {
  _$SaarthiDatabase(QueryExecutor e) : super(e);
  $SaarthiDatabaseManager get managers => $SaarthiDatabaseManager(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $DuesRecordsTable duesRecords = $DuesRecordsTable(this);
  late final $HealthEventsTable healthEvents = $HealthEventsTable(this);
  late final $EngineBaselinesTable engineBaselines = $EngineBaselinesTable(
    this,
  );
  late final $RoadEventsTable roadEvents = $RoadEventsTable(this);
  late final $PerfMetricsTable perfMetrics = $PerfMetricsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ledgerEntries,
    duesRecords,
    healthEvents,
    engineBaselines,
    roadEvents,
    perfMetrics,
  ];
}

typedef $$LedgerEntriesTableCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      required String id,
      required String entryType,
      required double amount,
      Value<String?> personName,
      Value<String> note,
      Value<String> rawTranscript,
      Value<String> language,
      Value<double> confidence,
      Value<DateTime> createdAt,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$LedgerEntriesTableUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<String> id,
      Value<String> entryType,
      Value<double> amount,
      Value<String?> personName,
      Value<String> note,
      Value<String> rawTranscript,
      Value<String> language,
      Value<double> confidence,
      Value<DateTime> createdAt,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$LedgerEntriesTableFilterComposer
    extends Composer<_$SaarthiDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryType => $composableBuilder(
    column: $table.entryType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawTranscript => $composableBuilder(
    column: $table.rawTranscript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerEntriesTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryType => $composableBuilder(
    column: $table.entryType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawTranscript => $composableBuilder(
    column: $table.rawTranscript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerEntriesTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryType =>
      $composableBuilder(column: $table.entryType, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get rawTranscript => $composableBuilder(
    column: $table.rawTranscript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $LedgerEntriesTable,
          LedgerEntry,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (
            LedgerEntry,
            BaseReferences<_$SaarthiDatabase, $LedgerEntriesTable, LedgerEntry>,
          ),
          LedgerEntry,
          PrefetchHooks Function()
        > {
  $$LedgerEntriesTableTableManager(
    _$SaarthiDatabase db,
    $LedgerEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryType = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> personName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> rawTranscript = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion(
                id: id,
                entryType: entryType,
                amount: amount,
                personName: personName,
                note: note,
                rawTranscript: rawTranscript,
                language: language,
                confidence: confidence,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryType,
                required double amount,
                Value<String?> personName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> rawTranscript = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion.insert(
                id: id,
                entryType: entryType,
                amount: amount,
                personName: personName,
                note: note,
                rawTranscript: rawTranscript,
                language: language,
                confidence: confidence,
                createdAt: createdAt,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $LedgerEntriesTable,
      LedgerEntry,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (
        LedgerEntry,
        BaseReferences<_$SaarthiDatabase, $LedgerEntriesTable, LedgerEntry>,
      ),
      LedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$DuesRecordsTableCreateCompanionBuilder =
    DuesRecordsCompanion Function({
      required String personName,
      Value<double> netBalance,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DuesRecordsTableUpdateCompanionBuilder =
    DuesRecordsCompanion Function({
      Value<String> personName,
      Value<double> netBalance,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DuesRecordsTableFilterComposer
    extends Composer<_$SaarthiDatabase, $DuesRecordsTable> {
  $$DuesRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get netBalance => $composableBuilder(
    column: $table.netBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuesRecordsTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $DuesRecordsTable> {
  $$DuesRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get netBalance => $composableBuilder(
    column: $table.netBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuesRecordsTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $DuesRecordsTable> {
  $$DuesRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get personName => $composableBuilder(
    column: $table.personName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get netBalance => $composableBuilder(
    column: $table.netBalance,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DuesRecordsTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $DuesRecordsTable,
          DuesRecord,
          $$DuesRecordsTableFilterComposer,
          $$DuesRecordsTableOrderingComposer,
          $$DuesRecordsTableAnnotationComposer,
          $$DuesRecordsTableCreateCompanionBuilder,
          $$DuesRecordsTableUpdateCompanionBuilder,
          (
            DuesRecord,
            BaseReferences<_$SaarthiDatabase, $DuesRecordsTable, DuesRecord>,
          ),
          DuesRecord,
          PrefetchHooks Function()
        > {
  $$DuesRecordsTableTableManager(_$SaarthiDatabase db, $DuesRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuesRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuesRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuesRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> personName = const Value.absent(),
                Value<double> netBalance = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuesRecordsCompanion(
                personName: personName,
                netBalance: netBalance,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personName,
                Value<double> netBalance = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuesRecordsCompanion.insert(
                personName: personName,
                netBalance: netBalance,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DuesRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $DuesRecordsTable,
      DuesRecord,
      $$DuesRecordsTableFilterComposer,
      $$DuesRecordsTableOrderingComposer,
      $$DuesRecordsTableAnnotationComposer,
      $$DuesRecordsTableCreateCompanionBuilder,
      $$DuesRecordsTableUpdateCompanionBuilder,
      (
        DuesRecord,
        BaseReferences<_$SaarthiDatabase, $DuesRecordsTable, DuesRecord>,
      ),
      DuesRecord,
      PrefetchHooks Function()
    >;
typedef $$HealthEventsTableCreateCompanionBuilder =
    HealthEventsCompanion Function({
      required String id,
      required String faultLabel,
      required double confidence,
      required String urgency,
      required String advice,
      Value<double> latencyMs,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$HealthEventsTableUpdateCompanionBuilder =
    HealthEventsCompanion Function({
      Value<String> id,
      Value<String> faultLabel,
      Value<double> confidence,
      Value<String> urgency,
      Value<String> advice,
      Value<double> latencyMs,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$HealthEventsTableFilterComposer
    extends Composer<_$SaarthiDatabase, $HealthEventsTable> {
  $$HealthEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faultLabel => $composableBuilder(
    column: $table.faultLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get advice => $composableBuilder(
    column: $table.advice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthEventsTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $HealthEventsTable> {
  $$HealthEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faultLabel => $composableBuilder(
    column: $table.faultLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get advice => $composableBuilder(
    column: $table.advice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthEventsTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $HealthEventsTable> {
  $$HealthEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get faultLabel => $composableBuilder(
    column: $table.faultLabel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get urgency =>
      $composableBuilder(column: $table.urgency, builder: (column) => column);

  GeneratedColumn<String> get advice =>
      $composableBuilder(column: $table.advice, builder: (column) => column);

  GeneratedColumn<double> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HealthEventsTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $HealthEventsTable,
          HealthEvent,
          $$HealthEventsTableFilterComposer,
          $$HealthEventsTableOrderingComposer,
          $$HealthEventsTableAnnotationComposer,
          $$HealthEventsTableCreateCompanionBuilder,
          $$HealthEventsTableUpdateCompanionBuilder,
          (
            HealthEvent,
            BaseReferences<_$SaarthiDatabase, $HealthEventsTable, HealthEvent>,
          ),
          HealthEvent,
          PrefetchHooks Function()
        > {
  $$HealthEventsTableTableManager(
    _$SaarthiDatabase db,
    $HealthEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> faultLabel = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> urgency = const Value.absent(),
                Value<String> advice = const Value.absent(),
                Value<double> latencyMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthEventsCompanion(
                id: id,
                faultLabel: faultLabel,
                confidence: confidence,
                urgency: urgency,
                advice: advice,
                latencyMs: latencyMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String faultLabel,
                required double confidence,
                required String urgency,
                required String advice,
                Value<double> latencyMs = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthEventsCompanion.insert(
                id: id,
                faultLabel: faultLabel,
                confidence: confidence,
                urgency: urgency,
                advice: advice,
                latencyMs: latencyMs,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $HealthEventsTable,
      HealthEvent,
      $$HealthEventsTableFilterComposer,
      $$HealthEventsTableOrderingComposer,
      $$HealthEventsTableAnnotationComposer,
      $$HealthEventsTableCreateCompanionBuilder,
      $$HealthEventsTableUpdateCompanionBuilder,
      (
        HealthEvent,
        BaseReferences<_$SaarthiDatabase, $HealthEventsTable, HealthEvent>,
      ),
      HealthEvent,
      PrefetchHooks Function()
    >;
typedef $$EngineBaselinesTableCreateCompanionBuilder =
    EngineBaselinesCompanion Function({
      required String id,
      required String label,
      required String embeddingJson,
      Value<int> sampleRate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$EngineBaselinesTableUpdateCompanionBuilder =
    EngineBaselinesCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<String> embeddingJson,
      Value<int> sampleRate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$EngineBaselinesTableFilterComposer
    extends Composer<_$SaarthiDatabase, $EngineBaselinesTable> {
  $$EngineBaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embeddingJson => $composableBuilder(
    column: $table.embeddingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EngineBaselinesTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $EngineBaselinesTable> {
  $$EngineBaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embeddingJson => $composableBuilder(
    column: $table.embeddingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EngineBaselinesTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $EngineBaselinesTable> {
  $$EngineBaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get embeddingJson => $composableBuilder(
    column: $table.embeddingJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EngineBaselinesTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $EngineBaselinesTable,
          EngineBaseline,
          $$EngineBaselinesTableFilterComposer,
          $$EngineBaselinesTableOrderingComposer,
          $$EngineBaselinesTableAnnotationComposer,
          $$EngineBaselinesTableCreateCompanionBuilder,
          $$EngineBaselinesTableUpdateCompanionBuilder,
          (
            EngineBaseline,
            BaseReferences<
              _$SaarthiDatabase,
              $EngineBaselinesTable,
              EngineBaseline
            >,
          ),
          EngineBaseline,
          PrefetchHooks Function()
        > {
  $$EngineBaselinesTableTableManager(
    _$SaarthiDatabase db,
    $EngineBaselinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EngineBaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EngineBaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EngineBaselinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> embeddingJson = const Value.absent(),
                Value<int> sampleRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EngineBaselinesCompanion(
                id: id,
                label: label,
                embeddingJson: embeddingJson,
                sampleRate: sampleRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required String embeddingJson,
                Value<int> sampleRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EngineBaselinesCompanion.insert(
                id: id,
                label: label,
                embeddingJson: embeddingJson,
                sampleRate: sampleRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EngineBaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $EngineBaselinesTable,
      EngineBaseline,
      $$EngineBaselinesTableFilterComposer,
      $$EngineBaselinesTableOrderingComposer,
      $$EngineBaselinesTableAnnotationComposer,
      $$EngineBaselinesTableCreateCompanionBuilder,
      $$EngineBaselinesTableUpdateCompanionBuilder,
      (
        EngineBaseline,
        BaseReferences<
          _$SaarthiDatabase,
          $EngineBaselinesTable,
          EngineBaseline
        >,
      ),
      EngineBaseline,
      PrefetchHooks Function()
    >;
typedef $$RoadEventsTableCreateCompanionBuilder =
    RoadEventsCompanion Function({
      required String id,
      required double latRounded,
      required double lngRounded,
      required String segmentKey,
      required String eventType,
      required double severity,
      Value<double> speedKmh,
      Value<String> source,
      Value<DateTime> recordedAt,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$RoadEventsTableUpdateCompanionBuilder =
    RoadEventsCompanion Function({
      Value<String> id,
      Value<double> latRounded,
      Value<double> lngRounded,
      Value<String> segmentKey,
      Value<String> eventType,
      Value<double> severity,
      Value<double> speedKmh,
      Value<String> source,
      Value<DateTime> recordedAt,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$RoadEventsTableFilterComposer
    extends Composer<_$SaarthiDatabase, $RoadEventsTable> {
  $$RoadEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latRounded => $composableBuilder(
    column: $table.latRounded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lngRounded => $composableBuilder(
    column: $table.lngRounded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get segmentKey => $composableBuilder(
    column: $table.segmentKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoadEventsTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $RoadEventsTable> {
  $$RoadEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latRounded => $composableBuilder(
    column: $table.latRounded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lngRounded => $composableBuilder(
    column: $table.lngRounded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get segmentKey => $composableBuilder(
    column: $table.segmentKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoadEventsTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $RoadEventsTable> {
  $$RoadEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latRounded => $composableBuilder(
    column: $table.latRounded,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lngRounded => $composableBuilder(
    column: $table.lngRounded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get segmentKey => $composableBuilder(
    column: $table.segmentKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<double> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$RoadEventsTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $RoadEventsTable,
          RoadEvent,
          $$RoadEventsTableFilterComposer,
          $$RoadEventsTableOrderingComposer,
          $$RoadEventsTableAnnotationComposer,
          $$RoadEventsTableCreateCompanionBuilder,
          $$RoadEventsTableUpdateCompanionBuilder,
          (
            RoadEvent,
            BaseReferences<_$SaarthiDatabase, $RoadEventsTable, RoadEvent>,
          ),
          RoadEvent,
          PrefetchHooks Function()
        > {
  $$RoadEventsTableTableManager(_$SaarthiDatabase db, $RoadEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoadEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoadEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoadEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<double> latRounded = const Value.absent(),
                Value<double> lngRounded = const Value.absent(),
                Value<String> segmentKey = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<double> severity = const Value.absent(),
                Value<double> speedKmh = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoadEventsCompanion(
                id: id,
                latRounded: latRounded,
                lngRounded: lngRounded,
                segmentKey: segmentKey,
                eventType: eventType,
                severity: severity,
                speedKmh: speedKmh,
                source: source,
                recordedAt: recordedAt,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required double latRounded,
                required double lngRounded,
                required String segmentKey,
                required String eventType,
                required double severity,
                Value<double> speedKmh = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoadEventsCompanion.insert(
                id: id,
                latRounded: latRounded,
                lngRounded: lngRounded,
                segmentKey: segmentKey,
                eventType: eventType,
                severity: severity,
                speedKmh: speedKmh,
                source: source,
                recordedAt: recordedAt,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoadEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $RoadEventsTable,
      RoadEvent,
      $$RoadEventsTableFilterComposer,
      $$RoadEventsTableOrderingComposer,
      $$RoadEventsTableAnnotationComposer,
      $$RoadEventsTableCreateCompanionBuilder,
      $$RoadEventsTableUpdateCompanionBuilder,
      (
        RoadEvent,
        BaseReferences<_$SaarthiDatabase, $RoadEventsTable, RoadEvent>,
      ),
      RoadEvent,
      PrefetchHooks Function()
    >;
typedef $$PerfMetricsTableCreateCompanionBuilder =
    PerfMetricsCompanion Function({
      Value<int> id,
      required String category,
      required String name,
      required double value,
      required String unit,
      Value<DateTime> recordedAt,
    });
typedef $$PerfMetricsTableUpdateCompanionBuilder =
    PerfMetricsCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<String> name,
      Value<double> value,
      Value<String> unit,
      Value<DateTime> recordedAt,
    });

class $$PerfMetricsTableFilterComposer
    extends Composer<_$SaarthiDatabase, $PerfMetricsTable> {
  $$PerfMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PerfMetricsTableOrderingComposer
    extends Composer<_$SaarthiDatabase, $PerfMetricsTable> {
  $$PerfMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerfMetricsTableAnnotationComposer
    extends Composer<_$SaarthiDatabase, $PerfMetricsTable> {
  $$PerfMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$PerfMetricsTableTableManager
    extends
        RootTableManager<
          _$SaarthiDatabase,
          $PerfMetricsTable,
          PerfMetric,
          $$PerfMetricsTableFilterComposer,
          $$PerfMetricsTableOrderingComposer,
          $$PerfMetricsTableAnnotationComposer,
          $$PerfMetricsTableCreateCompanionBuilder,
          $$PerfMetricsTableUpdateCompanionBuilder,
          (
            PerfMetric,
            BaseReferences<_$SaarthiDatabase, $PerfMetricsTable, PerfMetric>,
          ),
          PerfMetric,
          PrefetchHooks Function()
        > {
  $$PerfMetricsTableTableManager(_$SaarthiDatabase db, $PerfMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => PerfMetricsCompanion(
                id: id,
                category: category,
                name: name,
                value: value,
                unit: unit,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required String name,
                required double value,
                required String unit,
                Value<DateTime> recordedAt = const Value.absent(),
              }) => PerfMetricsCompanion.insert(
                id: id,
                category: category,
                name: name,
                value: value,
                unit: unit,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerfMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$SaarthiDatabase,
      $PerfMetricsTable,
      PerfMetric,
      $$PerfMetricsTableFilterComposer,
      $$PerfMetricsTableOrderingComposer,
      $$PerfMetricsTableAnnotationComposer,
      $$PerfMetricsTableCreateCompanionBuilder,
      $$PerfMetricsTableUpdateCompanionBuilder,
      (
        PerfMetric,
        BaseReferences<_$SaarthiDatabase, $PerfMetricsTable, PerfMetric>,
      ),
      PerfMetric,
      PrefetchHooks Function()
    >;

class $SaarthiDatabaseManager {
  final _$SaarthiDatabase _db;
  $SaarthiDatabaseManager(this._db);
  $$LedgerEntriesTableTableManager get ledgerEntries =>
      $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$DuesRecordsTableTableManager get duesRecords =>
      $$DuesRecordsTableTableManager(_db, _db.duesRecords);
  $$HealthEventsTableTableManager get healthEvents =>
      $$HealthEventsTableTableManager(_db, _db.healthEvents);
  $$EngineBaselinesTableTableManager get engineBaselines =>
      $$EngineBaselinesTableTableManager(_db, _db.engineBaselines);
  $$RoadEventsTableTableManager get roadEvents =>
      $$RoadEventsTableTableManager(_db, _db.roadEvents);
  $$PerfMetricsTableTableManager get perfMetrics =>
      $$PerfMetricsTableTableManager(_db, _db.perfMetrics);
}
