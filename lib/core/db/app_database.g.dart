// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $EntryRowsTable extends EntryRows
    with TableInfo<$EntryRowsTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteIdMeta = const VerificationMeta('siteId');
  @override
  late final GeneratedColumn<String> siteId = GeneratedColumn<String>(
    'site_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateLabelMeta = const VerificationMeta(
    'stateLabel',
  );
  @override
  late final GeneratedColumn<String> stateLabel = GeneratedColumn<String>(
    'state_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decidedByMeta = const VerificationMeta(
    'decidedBy',
  );
  @override
  late final GeneratedColumn<String> decidedBy = GeneratedColumn<String>(
    'decided_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAt = GeneratedColumn<DateTime>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triesMeta = const VerificationMeta('tries');
  @override
  late final GeneratedColumn<int> tries = GeneratedColumn<int>(
    'tries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta(
    'nextTryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    kind,
    siteId,
    capturedAt,
    state,
    body,
    stateLabel,
    reason,
    result,
    decidedBy,
    decidedAt,
    tries,
    nextTryAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entry_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('site_id')) {
      context.handle(
        _siteIdMeta,
        siteId.isAcceptableOrUnknown(data['site_id']!, _siteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_siteIdMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('state_label')) {
      context.handle(
        _stateLabelMeta,
        stateLabel.isAcceptableOrUnknown(data['state_label']!, _stateLabelMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    }
    if (data.containsKey('decided_by')) {
      context.handle(
        _decidedByMeta,
        decidedBy.isAcceptableOrUnknown(data['decided_by']!, _decidedByMeta),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    }
    if (data.containsKey('tries')) {
      context.handle(
        _triesMeta,
        tries.isAcceptableOrUnknown(data['tries']!, _triesMeta),
      );
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextTryAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      siteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_id'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      stateLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_label'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      ),
      decidedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_by'],
      ),
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at'],
      ),
      tries: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tries'],
      )!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      )!,
    );
  }

  @override
  $EntryRowsTable createAlias(String alias) {
    return $EntryRowsTable(attachedDatabase, alias);
  }
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final String id;

  /// The person who recorded it: never sent by somebody else (SYNC.md §7).
  final String ownerId;
  final String kind;
  final String siteId;
  final DateTime capturedAt;
  final String state;

  /// The draft as JSON: what is sent, and what « Corriger » gives back.
  final String body;

  /// What the server says of it.
  final String? stateLabel;
  final String? reason;
  final String? result;
  final String? decidedBy;
  final DateTime? decidedAt;
  final int tries;
  final DateTime nextTryAt;
  const EntryRow({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.siteId,
    required this.capturedAt,
    required this.state,
    required this.body,
    this.stateLabel,
    this.reason,
    this.result,
    this.decidedBy,
    this.decidedAt,
    required this.tries,
    required this.nextTryAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['site_id'] = Variable<String>(siteId);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    map['state'] = Variable<String>(state);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || stateLabel != null) {
      map['state_label'] = Variable<String>(stateLabel);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || result != null) {
      map['result'] = Variable<String>(result);
    }
    if (!nullToAbsent || decidedBy != null) {
      map['decided_by'] = Variable<String>(decidedBy);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<DateTime>(decidedAt);
    }
    map['tries'] = Variable<int>(tries);
    map['next_try_at'] = Variable<DateTime>(nextTryAt);
    return map;
  }

  EntryRowsCompanion toCompanion(bool nullToAbsent) {
    return EntryRowsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      kind: Value(kind),
      siteId: Value(siteId),
      capturedAt: Value(capturedAt),
      state: Value(state),
      body: Value(body),
      stateLabel: stateLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(stateLabel),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      result: result == null && nullToAbsent
          ? const Value.absent()
          : Value(result),
      decidedBy: decidedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedBy),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      tries: Value(tries),
      nextTryAt: Value(nextTryAt),
    );
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      kind: serializer.fromJson<String>(json['kind']),
      siteId: serializer.fromJson<String>(json['siteId']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      state: serializer.fromJson<String>(json['state']),
      body: serializer.fromJson<String>(json['body']),
      stateLabel: serializer.fromJson<String?>(json['stateLabel']),
      reason: serializer.fromJson<String?>(json['reason']),
      result: serializer.fromJson<String?>(json['result']),
      decidedBy: serializer.fromJson<String?>(json['decidedBy']),
      decidedAt: serializer.fromJson<DateTime?>(json['decidedAt']),
      tries: serializer.fromJson<int>(json['tries']),
      nextTryAt: serializer.fromJson<DateTime>(json['nextTryAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'siteId': serializer.toJson<String>(siteId),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'state': serializer.toJson<String>(state),
      'body': serializer.toJson<String>(body),
      'stateLabel': serializer.toJson<String?>(stateLabel),
      'reason': serializer.toJson<String?>(reason),
      'result': serializer.toJson<String?>(result),
      'decidedBy': serializer.toJson<String?>(decidedBy),
      'decidedAt': serializer.toJson<DateTime?>(decidedAt),
      'tries': serializer.toJson<int>(tries),
      'nextTryAt': serializer.toJson<DateTime>(nextTryAt),
    };
  }

  EntryRow copyWith({
    String? id,
    String? ownerId,
    String? kind,
    String? siteId,
    DateTime? capturedAt,
    String? state,
    String? body,
    Value<String?> stateLabel = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> result = const Value.absent(),
    Value<String?> decidedBy = const Value.absent(),
    Value<DateTime?> decidedAt = const Value.absent(),
    int? tries,
    DateTime? nextTryAt,
  }) => EntryRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    siteId: siteId ?? this.siteId,
    capturedAt: capturedAt ?? this.capturedAt,
    state: state ?? this.state,
    body: body ?? this.body,
    stateLabel: stateLabel.present ? stateLabel.value : this.stateLabel,
    reason: reason.present ? reason.value : this.reason,
    result: result.present ? result.value : this.result,
    decidedBy: decidedBy.present ? decidedBy.value : this.decidedBy,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
    tries: tries ?? this.tries,
    nextTryAt: nextTryAt ?? this.nextTryAt,
  );
  EntryRow copyWithCompanion(EntryRowsCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      siteId: data.siteId.present ? data.siteId.value : this.siteId,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      state: data.state.present ? data.state.value : this.state,
      body: data.body.present ? data.body.value : this.body,
      stateLabel: data.stateLabel.present
          ? data.stateLabel.value
          : this.stateLabel,
      reason: data.reason.present ? data.reason.value : this.reason,
      result: data.result.present ? data.result.value : this.result,
      decidedBy: data.decidedBy.present ? data.decidedBy.value : this.decidedBy,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      tries: data.tries.present ? data.tries.value : this.tries,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('siteId: $siteId, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('state: $state, ')
          ..write('body: $body, ')
          ..write('stateLabel: $stateLabel, ')
          ..write('reason: $reason, ')
          ..write('result: $result, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    kind,
    siteId,
    capturedAt,
    state,
    body,
    stateLabel,
    reason,
    result,
    decidedBy,
    decidedAt,
    tries,
    nextTryAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.siteId == this.siteId &&
          other.capturedAt == this.capturedAt &&
          other.state == this.state &&
          other.body == this.body &&
          other.stateLabel == this.stateLabel &&
          other.reason == this.reason &&
          other.result == this.result &&
          other.decidedBy == this.decidedBy &&
          other.decidedAt == this.decidedAt &&
          other.tries == this.tries &&
          other.nextTryAt == this.nextTryAt);
}

class EntryRowsCompanion extends UpdateCompanion<EntryRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> kind;
  final Value<String> siteId;
  final Value<DateTime> capturedAt;
  final Value<String> state;
  final Value<String> body;
  final Value<String?> stateLabel;
  final Value<String?> reason;
  final Value<String?> result;
  final Value<String?> decidedBy;
  final Value<DateTime?> decidedAt;
  final Value<int> tries;
  final Value<DateTime> nextTryAt;
  final Value<int> rowid;
  const EntryRowsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.siteId = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.state = const Value.absent(),
    this.body = const Value.absent(),
    this.stateLabel = const Value.absent(),
    this.reason = const Value.absent(),
    this.result = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntryRowsCompanion.insert({
    required String id,
    required String ownerId,
    required String kind,
    required String siteId,
    required DateTime capturedAt,
    required String state,
    required String body,
    this.stateLabel = const Value.absent(),
    this.reason = const Value.absent(),
    this.result = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.tries = const Value.absent(),
    required DateTime nextTryAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       kind = Value(kind),
       siteId = Value(siteId),
       capturedAt = Value(capturedAt),
       state = Value(state),
       body = Value(body),
       nextTryAt = Value(nextTryAt);
  static Insertable<EntryRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? kind,
    Expression<String>? siteId,
    Expression<DateTime>? capturedAt,
    Expression<String>? state,
    Expression<String>? body,
    Expression<String>? stateLabel,
    Expression<String>? reason,
    Expression<String>? result,
    Expression<String>? decidedBy,
    Expression<DateTime>? decidedAt,
    Expression<int>? tries,
    Expression<DateTime>? nextTryAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (siteId != null) 'site_id': siteId,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (state != null) 'state': state,
      if (body != null) 'body': body,
      if (stateLabel != null) 'state_label': stateLabel,
      if (reason != null) 'reason': reason,
      if (result != null) 'result': result,
      if (decidedBy != null) 'decided_by': decidedBy,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (tries != null) 'tries': tries,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntryRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? kind,
    Value<String>? siteId,
    Value<DateTime>? capturedAt,
    Value<String>? state,
    Value<String>? body,
    Value<String?>? stateLabel,
    Value<String?>? reason,
    Value<String?>? result,
    Value<String?>? decidedBy,
    Value<DateTime?>? decidedAt,
    Value<int>? tries,
    Value<DateTime>? nextTryAt,
    Value<int>? rowid,
  }) {
    return EntryRowsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      siteId: siteId ?? this.siteId,
      capturedAt: capturedAt ?? this.capturedAt,
      state: state ?? this.state,
      body: body ?? this.body,
      stateLabel: stateLabel ?? this.stateLabel,
      reason: reason ?? this.reason,
      result: result ?? this.result,
      decidedBy: decidedBy ?? this.decidedBy,
      decidedAt: decidedAt ?? this.decidedAt,
      tries: tries ?? this.tries,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (siteId.present) {
      map['site_id'] = Variable<String>(siteId.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (stateLabel.present) {
      map['state_label'] = Variable<String>(stateLabel.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (decidedBy.present) {
      map['decided_by'] = Variable<String>(decidedBy.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(decidedAt.value);
    }
    if (tries.present) {
      map['tries'] = Variable<int>(tries.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('siteId: $siteId, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('state: $state, ')
          ..write('body: $body, ')
          ..write('stateLabel: $stateLabel, ')
          ..write('reason: $reason, ')
          ..write('result: $result, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaRowsTable extends MediaRows
    with TableInfo<$MediaRowsTable, MediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES entry_rows (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triesMeta = const VerificationMeta('tries');
  @override
  late final GeneratedColumn<int> tries = GeneratedColumn<int>(
    'tries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta(
    'nextTryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    kind,
    path,
    sha256,
    state,
    tries,
    nextTryAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('tries')) {
      context.handle(
        _triesMeta,
        tries.isAcceptableOrUnknown(data['tries']!, _triesMeta),
      );
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextTryAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      tries: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tries'],
      )!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaRowsTable createAlias(String alias) {
    return $MediaRowsTable(attachedDatabase, alias);
  }
}

class MediaRow extends DataClass implements Insertable<MediaRow> {
  final String id;
  final String entryId;
  final String kind;
  final String path;
  final String sha256;
  final String state;
  final int tries;
  final DateTime nextTryAt;
  final DateTime createdAt;
  const MediaRow({
    required this.id,
    required this.entryId,
    required this.kind,
    required this.path,
    required this.sha256,
    required this.state,
    required this.tries,
    required this.nextTryAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['kind'] = Variable<String>(kind);
    map['path'] = Variable<String>(path);
    map['sha256'] = Variable<String>(sha256);
    map['state'] = Variable<String>(state);
    map['tries'] = Variable<int>(tries);
    map['next_try_at'] = Variable<DateTime>(nextTryAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediaRowsCompanion toCompanion(bool nullToAbsent) {
    return MediaRowsCompanion(
      id: Value(id),
      entryId: Value(entryId),
      kind: Value(kind),
      path: Value(path),
      sha256: Value(sha256),
      state: Value(state),
      tries: Value(tries),
      nextTryAt: Value(nextTryAt),
      createdAt: Value(createdAt),
    );
  }

  factory MediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaRow(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entryId']),
      kind: serializer.fromJson<String>(json['kind']),
      path: serializer.fromJson<String>(json['path']),
      sha256: serializer.fromJson<String>(json['sha256']),
      state: serializer.fromJson<String>(json['state']),
      tries: serializer.fromJson<int>(json['tries']),
      nextTryAt: serializer.fromJson<DateTime>(json['nextTryAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entryId': serializer.toJson<String>(entryId),
      'kind': serializer.toJson<String>(kind),
      'path': serializer.toJson<String>(path),
      'sha256': serializer.toJson<String>(sha256),
      'state': serializer.toJson<String>(state),
      'tries': serializer.toJson<int>(tries),
      'nextTryAt': serializer.toJson<DateTime>(nextTryAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MediaRow copyWith({
    String? id,
    String? entryId,
    String? kind,
    String? path,
    String? sha256,
    String? state,
    int? tries,
    DateTime? nextTryAt,
    DateTime? createdAt,
  }) => MediaRow(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    kind: kind ?? this.kind,
    path: path ?? this.path,
    sha256: sha256 ?? this.sha256,
    state: state ?? this.state,
    tries: tries ?? this.tries,
    nextTryAt: nextTryAt ?? this.nextTryAt,
    createdAt: createdAt ?? this.createdAt,
  );
  MediaRow copyWithCompanion(MediaRowsCompanion data) {
    return MediaRow(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      kind: data.kind.present ? data.kind.value : this.kind,
      path: data.path.present ? data.path.value : this.path,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      state: data.state.present ? data.state.value : this.state,
      tries: data.tries.present ? data.tries.value : this.tries,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaRow(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    kind,
    path,
    sha256,
    state,
    tries,
    nextTryAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaRow &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.kind == this.kind &&
          other.path == this.path &&
          other.sha256 == this.sha256 &&
          other.state == this.state &&
          other.tries == this.tries &&
          other.nextTryAt == this.nextTryAt &&
          other.createdAt == this.createdAt);
}

class MediaRowsCompanion extends UpdateCompanion<MediaRow> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> kind;
  final Value<String> path;
  final Value<String> sha256;
  final Value<String> state;
  final Value<int> tries;
  final Value<DateTime> nextTryAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MediaRowsCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.kind = const Value.absent(),
    this.path = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.state = const Value.absent(),
    this.tries = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaRowsCompanion.insert({
    required String id,
    required String entryId,
    required String kind,
    required String path,
    required String sha256,
    required String state,
    this.tries = const Value.absent(),
    required DateTime nextTryAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       kind = Value(kind),
       path = Value(path),
       sha256 = Value(sha256),
       state = Value(state),
       nextTryAt = Value(nextTryAt),
       createdAt = Value(createdAt);
  static Insertable<MediaRow> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? kind,
    Expression<String>? path,
    Expression<String>? sha256,
    Expression<String>? state,
    Expression<int>? tries,
    Expression<DateTime>? nextTryAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (kind != null) 'kind': kind,
      if (path != null) 'path': path,
      if (sha256 != null) 'sha256': sha256,
      if (state != null) 'state': state,
      if (tries != null) 'tries': tries,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? kind,
    Value<String>? path,
    Value<String>? sha256,
    Value<String>? state,
    Value<int>? tries,
    Value<DateTime>? nextTryAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MediaRowsCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      kind: kind ?? this.kind,
      path: path ?? this.path,
      sha256: sha256 ?? this.sha256,
      state: state ?? this.state,
      tries: tries ?? this.tries,
      nextTryAt: nextTryAt ?? this.nextTryAt,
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
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (tries.present) {
      map['tries'] = Variable<int>(tries.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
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
    return (StringBuffer('MediaRowsCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('sha256: $sha256, ')
          ..write('state: $state, ')
          ..write('tries: $tries, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftRowsTable extends DraftRows
    with TableInfo<$DraftRowsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ownerId, kind, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DraftRowsTable createAlias(String alias) {
    return $DraftRowsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String id;
  final String ownerId;
  final String kind;
  final String body;
  final DateTime updatedAt;
  const DraftRow({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.body,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DraftRowsCompanion toCompanion(bool nullToAbsent) {
    return DraftRowsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      kind: Value(kind),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      kind: serializer.fromJson<String>(json['kind']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DraftRow copyWith({
    String? id,
    String? ownerId,
    String? kind,
    String? body,
    DateTime? updatedAt,
  }) => DraftRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DraftRow copyWithCompanion(DraftRowsCompanion data) {
    return DraftRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, kind, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class DraftRowsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> kind;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DraftRowsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftRowsCompanion.insert({
    required String id,
    required String ownerId,
    required String kind,
    required String body,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       kind = Value(kind),
       body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<DraftRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? kind,
    Value<String>? body,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftRowsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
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
    return (StringBuffer('DraftRowsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeptRowsTable extends KeptRows with TableInfo<$KeptRowsTable, KeptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeptRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, body, etag, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kept_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KeptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeptRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $KeptRowsTable createAlias(String alias) {
    return $KeptRowsTable(attachedDatabase, alias);
  }
}

class KeptRow extends DataClass implements Insertable<KeptRow> {
  final String key;
  final String body;
  final String? etag;
  final DateTime at;
  const KeptRow({
    required this.key,
    required this.body,
    this.etag,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  KeptRowsCompanion toCompanion(bool nullToAbsent) {
    return KeptRowsCompanion(
      key: Value(key),
      body: Value(body),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      at: Value(at),
    );
  }

  factory KeptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeptRow(
      key: serializer.fromJson<String>(json['key']),
      body: serializer.fromJson<String>(json['body']),
      etag: serializer.fromJson<String?>(json['etag']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'body': serializer.toJson<String>(body),
      'etag': serializer.toJson<String?>(etag),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  KeptRow copyWith({
    String? key,
    String? body,
    Value<String?> etag = const Value.absent(),
    DateTime? at,
  }) => KeptRow(
    key: key ?? this.key,
    body: body ?? this.body,
    etag: etag.present ? etag.value : this.etag,
    at: at ?? this.at,
  );
  KeptRow copyWithCompanion(KeptRowsCompanion data) {
    return KeptRow(
      key: data.key.present ? data.key.value : this.key,
      body: data.body.present ? data.body.value : this.body,
      etag: data.etag.present ? data.etag.value : this.etag,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeptRow(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('etag: $etag, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, body, etag, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeptRow &&
          other.key == this.key &&
          other.body == this.body &&
          other.etag == this.etag &&
          other.at == this.at);
}

class KeptRowsCompanion extends UpdateCompanion<KeptRow> {
  final Value<String> key;
  final Value<String> body;
  final Value<String?> etag;
  final Value<DateTime> at;
  final Value<int> rowid;
  const KeptRowsCompanion({
    this.key = const Value.absent(),
    this.body = const Value.absent(),
    this.etag = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeptRowsCompanion.insert({
    required String key,
    required String body,
    this.etag = const Value.absent(),
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       body = Value(body),
       at = Value(at);
  static Insertable<KeptRow> custom({
    Expression<String>? key,
    Expression<String>? body,
    Expression<String>? etag,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (body != null) 'body': body,
      if (etag != null) 'etag': etag,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeptRowsCompanion copyWith({
    Value<String>? key,
    Value<String>? body,
    Value<String?>? etag,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return KeptRowsCompanion(
      key: key ?? this.key,
      body: body ?? this.body,
      etag: etag ?? this.etag,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeptRowsCompanion(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('etag: $etag, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EntryRowsTable entryRows = $EntryRowsTable(this);
  late final $MediaRowsTable mediaRows = $MediaRowsTable(this);
  late final $DraftRowsTable draftRows = $DraftRowsTable(this);
  late final $KeptRowsTable keptRows = $KeptRowsTable(this);
  late final Index ixEntryQueue = Index(
    'ix_entry_queue',
    'CREATE INDEX ix_entry_queue ON entry_rows (owner_id, state, next_try_at)',
  );
  late final Index ixMediaEntry = Index(
    'ix_media_entry',
    'CREATE INDEX ix_media_entry ON media_rows (entry_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    entryRows,
    mediaRows,
    draftRows,
    keptRows,
    ixEntryQueue,
    ixMediaEntry,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$EntryRowsTableCreateCompanionBuilder =
    EntryRowsCompanion Function({
      required String id,
      required String ownerId,
      required String kind,
      required String siteId,
      required DateTime capturedAt,
      required String state,
      required String body,
      Value<String?> stateLabel,
      Value<String?> reason,
      Value<String?> result,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<int> tries,
      required DateTime nextTryAt,
      Value<int> rowid,
    });
typedef $$EntryRowsTableUpdateCompanionBuilder =
    EntryRowsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> kind,
      Value<String> siteId,
      Value<DateTime> capturedAt,
      Value<String> state,
      Value<String> body,
      Value<String?> stateLabel,
      Value<String?> reason,
      Value<String?> result,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<int> tries,
      Value<DateTime> nextTryAt,
      Value<int> rowid,
    });

final class $$EntryRowsTableReferences
    extends BaseReferences<_$AppDatabase, $EntryRowsTable, EntryRow> {
  $$EntryRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MediaRowsTable, List<MediaRow>>
  _mediaRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaRows,
    aliasName: 'entry_rows__id__media_rows__entry_id',
  );

  $$MediaRowsTableProcessedTableManager get mediaRowsRefs {
    final manager = $$MediaRowsTableTableManager(
      $_db,
      $_db.mediaRows,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EntryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $EntryRowsTable> {
  $$EntryRowsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteId => $composableBuilder(
    column: $table.siteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateLabel => $composableBuilder(
    column: $table.stateLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tries => $composableBuilder(
    column: $table.tries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mediaRowsRefs(
    Expression<bool> Function($$MediaRowsTableFilterComposer f) f,
  ) {
    final $$MediaRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaRows,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaRowsTableFilterComposer(
            $db: $db,
            $table: $db.mediaRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntryRowsTable> {
  $$EntryRowsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteId => $composableBuilder(
    column: $table.siteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateLabel => $composableBuilder(
    column: $table.stateLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tries => $composableBuilder(
    column: $table.tries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntryRowsTable> {
  $$EntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get siteId =>
      $composableBuilder(column: $table.siteId, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get stateLabel => $composableBuilder(
    column: $table.stateLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get decidedBy =>
      $composableBuilder(column: $table.decidedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  Expression<T> mediaRowsRefs<T extends Object>(
    Expression<T> Function($$MediaRowsTableAnnotationComposer a) f,
  ) {
    final $$MediaRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaRows,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntryRowsTable,
          EntryRow,
          $$EntryRowsTableFilterComposer,
          $$EntryRowsTableOrderingComposer,
          $$EntryRowsTableAnnotationComposer,
          $$EntryRowsTableCreateCompanionBuilder,
          $$EntryRowsTableUpdateCompanionBuilder,
          (EntryRow, $$EntryRowsTableReferences),
          EntryRow,
          PrefetchHooks Function({bool mediaRowsRefs})
        > {
  $$EntryRowsTableTableManager(_$AppDatabase db, $EntryRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> siteId = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> stateLabel = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> result = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<int> tries = const Value.absent(),
                Value<DateTime> nextTryAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntryRowsCompanion(
                id: id,
                ownerId: ownerId,
                kind: kind,
                siteId: siteId,
                capturedAt: capturedAt,
                state: state,
                body: body,
                stateLabel: stateLabel,
                reason: reason,
                result: result,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                tries: tries,
                nextTryAt: nextTryAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String kind,
                required String siteId,
                required DateTime capturedAt,
                required String state,
                required String body,
                Value<String?> stateLabel = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> result = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<int> tries = const Value.absent(),
                required DateTime nextTryAt,
                Value<int> rowid = const Value.absent(),
              }) => EntryRowsCompanion.insert(
                id: id,
                ownerId: ownerId,
                kind: kind,
                siteId: siteId,
                capturedAt: capturedAt,
                state: state,
                body: body,
                stateLabel: stateLabel,
                reason: reason,
                result: result,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                tries: tries,
                nextTryAt: nextTryAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntryRowsTable, EntryRow>(table),
                  $$EntryRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mediaRowsRefs) db.mediaRows],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mediaRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      EntryRow,
                      $EntryRowsTable,
                      MediaRow,
                      $MediaRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$EntryRowsTableReferences
                          ._mediaRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EntryRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).mediaRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'entry_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EntryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntryRowsTable,
      EntryRow,
      $$EntryRowsTableFilterComposer,
      $$EntryRowsTableOrderingComposer,
      $$EntryRowsTableAnnotationComposer,
      $$EntryRowsTableCreateCompanionBuilder,
      $$EntryRowsTableUpdateCompanionBuilder,
      (EntryRow, $$EntryRowsTableReferences),
      EntryRow,
      PrefetchHooks Function({bool mediaRowsRefs})
    >;
typedef $$MediaRowsTableCreateCompanionBuilder =
    MediaRowsCompanion Function({
      required String id,
      required String entryId,
      required String kind,
      required String path,
      required String sha256,
      required String state,
      Value<int> tries,
      required DateTime nextTryAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MediaRowsTableUpdateCompanionBuilder =
    MediaRowsCompanion Function({
      Value<String> id,
      Value<String> entryId,
      Value<String> kind,
      Value<String> path,
      Value<String> sha256,
      Value<String> state,
      Value<int> tries,
      Value<DateTime> nextTryAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MediaRowsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaRowsTable, MediaRow> {
  $$MediaRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EntryRowsTable _entryIdTable(_$AppDatabase db) =>
      db.entryRows.createAlias('media_rows__entry_id__entry_rows__id');

  $$EntryRowsTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$EntryRowsTableTableManager(
      $_db,
      $_db.entryRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaRowsTable> {
  $$MediaRowsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tries => $composableBuilder(
    column: $table.tries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$EntryRowsTableFilterComposer get entryId {
    final $$EntryRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entryRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntryRowsTableFilterComposer(
            $db: $db,
            $table: $db.entryRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaRowsTable> {
  $$MediaRowsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tries => $composableBuilder(
    column: $table.tries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$EntryRowsTableOrderingComposer get entryId {
    final $$EntryRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entryRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntryRowsTableOrderingComposer(
            $db: $db,
            $table: $db.entryRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaRowsTable> {
  $$MediaRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get tries =>
      $composableBuilder(column: $table.tries, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$EntryRowsTableAnnotationComposer get entryId {
    final $$EntryRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entryRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntryRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.entryRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaRowsTable,
          MediaRow,
          $$MediaRowsTableFilterComposer,
          $$MediaRowsTableOrderingComposer,
          $$MediaRowsTableAnnotationComposer,
          $$MediaRowsTableCreateCompanionBuilder,
          $$MediaRowsTableUpdateCompanionBuilder,
          (MediaRow, $$MediaRowsTableReferences),
          MediaRow,
          PrefetchHooks Function({bool entryId})
        > {
  $$MediaRowsTableTableManager(_$AppDatabase db, $MediaRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> tries = const Value.absent(),
                Value<DateTime> nextTryAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaRowsCompanion(
                id: id,
                entryId: entryId,
                kind: kind,
                path: path,
                sha256: sha256,
                state: state,
                tries: tries,
                nextTryAt: nextTryAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String kind,
                required String path,
                required String sha256,
                required String state,
                Value<int> tries = const Value.absent(),
                required DateTime nextTryAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaRowsCompanion.insert(
                id: id,
                entryId: entryId,
                kind: kind,
                path: path,
                sha256: sha256,
                state: state,
                tries: tries,
                nextTryAt: nextTryAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaRowsTable, MediaRow>(table),
                  $$MediaRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $$MediaRowsTableReferences
                                    ._entryIdTable(db),
                                referencedColumn: $$MediaRowsTableReferences
                                    ._entryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaRowsTable,
      MediaRow,
      $$MediaRowsTableFilterComposer,
      $$MediaRowsTableOrderingComposer,
      $$MediaRowsTableAnnotationComposer,
      $$MediaRowsTableCreateCompanionBuilder,
      $$MediaRowsTableUpdateCompanionBuilder,
      (MediaRow, $$MediaRowsTableReferences),
      MediaRow,
      PrefetchHooks Function({bool entryId})
    >;
typedef $$DraftRowsTableCreateCompanionBuilder =
    DraftRowsCompanion Function({
      required String id,
      required String ownerId,
      required String kind,
      required String body,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DraftRowsTableUpdateCompanionBuilder =
    DraftRowsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> kind,
      Value<String> body,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DraftRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftRowsTable,
          DraftRow,
          $$DraftRowsTableFilterComposer,
          $$DraftRowsTableOrderingComposer,
          $$DraftRowsTableAnnotationComposer,
          $$DraftRowsTableCreateCompanionBuilder,
          $$DraftRowsTableUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $$DraftRowsTableTableManager(_$AppDatabase db, $DraftRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion(
                id: id,
                ownerId: ownerId,
                kind: kind,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String kind,
                required String body,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion.insert(
                id: id,
                ownerId: ownerId,
                kind: kind,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftRowsTable, DraftRow>(table),
                  BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftRowsTable,
      DraftRow,
      $$DraftRowsTableFilterComposer,
      $$DraftRowsTableOrderingComposer,
      $$DraftRowsTableAnnotationComposer,
      $$DraftRowsTableCreateCompanionBuilder,
      $$DraftRowsTableUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $$KeptRowsTableCreateCompanionBuilder =
    KeptRowsCompanion Function({
      required String key,
      required String body,
      Value<String?> etag,
      required DateTime at,
      Value<int> rowid,
    });
typedef $$KeptRowsTableUpdateCompanionBuilder =
    KeptRowsCompanion Function({
      Value<String> key,
      Value<String> body,
      Value<String?> etag,
      Value<DateTime> at,
      Value<int> rowid,
    });

class $$KeptRowsTableFilterComposer
    extends Composer<_$AppDatabase, $KeptRowsTable> {
  $$KeptRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeptRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $KeptRowsTable> {
  $$KeptRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeptRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KeptRowsTable> {
  $$KeptRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$KeptRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeptRowsTable,
          KeptRow,
          $$KeptRowsTableFilterComposer,
          $$KeptRowsTableOrderingComposer,
          $$KeptRowsTableAnnotationComposer,
          $$KeptRowsTableCreateCompanionBuilder,
          $$KeptRowsTableUpdateCompanionBuilder,
          (KeptRow, BaseReferences<_$AppDatabase, $KeptRowsTable, KeptRow>),
          KeptRow,
          PrefetchHooks Function()
        > {
  $$KeptRowsTableTableManager(_$AppDatabase db, $KeptRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeptRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeptRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeptRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeptRowsCompanion(
                key: key,
                body: body,
                etag: etag,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String body,
                Value<String?> etag = const Value.absent(),
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => KeptRowsCompanion.insert(
                key: key,
                body: body,
                etag: etag,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeptRowsTable, KeptRow>(table),
                  BaseReferences<_$AppDatabase, $KeptRowsTable, KeptRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeptRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeptRowsTable,
      KeptRow,
      $$KeptRowsTableFilterComposer,
      $$KeptRowsTableOrderingComposer,
      $$KeptRowsTableAnnotationComposer,
      $$KeptRowsTableCreateCompanionBuilder,
      $$KeptRowsTableUpdateCompanionBuilder,
      (KeptRow, BaseReferences<_$AppDatabase, $KeptRowsTable, KeptRow>),
      KeptRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EntryRowsTableTableManager get entryRows =>
      $$EntryRowsTableTableManager(_db, _db.entryRows);
  $$MediaRowsTableTableManager get mediaRows =>
      $$MediaRowsTableTableManager(_db, _db.mediaRows);
  $$DraftRowsTableTableManager get draftRows =>
      $$DraftRowsTableTableManager(_db, _db.draftRows);
  $$KeptRowsTableTableManager get keptRows =>
      $$KeptRowsTableTableManager(_db, _db.keptRows);
}
